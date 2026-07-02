using Amazon.Runtime;
using Amazon.S3;
using Amazon.S3.Model;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class RailwayS3StorageService : IStorageService
{
    private readonly IConfiguration _configuration;
    private readonly ILogger<RailwayS3StorageService> _logger;
    private IAmazonS3? _client;
    private string? _bucket;
    private string? _endpoint;

    public RailwayS3StorageService(
        IConfiguration configuration,
        ILogger<RailwayS3StorageService> logger)
    {
        _configuration = configuration;
        _logger = logger;
    }

    public async Task<string> UploadFileAsync(FileUploadRequest uploadRequest, CancellationToken cancellationToken = default)
    {
        var (client, bucket, _) = EnsureConfigured();
        var storageKey = BuildStorageKey(uploadRequest.Folder, uploadRequest.FileName);
        var request = new PutObjectRequest
        {
            BucketName = bucket,
            Key = storageKey,
            InputStream = uploadRequest.Content,
            ContentType = uploadRequest.ContentType ?? "application/octet-stream",
            AutoCloseStream = false
        };

        try
        {
            await client.PutObjectAsync(request, cancellationToken);
        }
        catch (AmazonS3Exception ex)
        {
            _logger.LogError(
                ex,
                "Railway S3 upload failed for bucket {Bucket} and key {StorageKey}. StatusCode={StatusCode}, ErrorCode={ErrorCode}",
                bucket,
                storageKey,
                ex.StatusCode,
                ex.ErrorCode);
            throw new InvalidOperationException("Storage upload failed. Check Railway bucket credentials, endpoint, bucket name, and region.", ex);
        }

        return storageKey;
    }

    public async Task<Stream> OpenReadAsync(string filePath, CancellationToken cancellationToken = default)
    {
        var (client, bucket, _) = EnsureConfigured();
        try
        {
            var response = await client.GetObjectAsync(bucket, filePath, cancellationToken);
            return response.ResponseStream;
        }
        catch (AmazonS3Exception ex)
        {
            _logger.LogError(
                ex,
                "Railway S3 download failed for bucket {Bucket} and key {StorageKey}. StatusCode={StatusCode}, ErrorCode={ErrorCode}",
                bucket,
                filePath,
                ex.StatusCode,
                ex.ErrorCode);
            throw new InvalidOperationException("Storage download failed. Check Railway bucket credentials, endpoint, bucket name, and region.", ex);
        }
    }

    public Task DeleteFileAsync(string filePath, CancellationToken cancellationToken = default)
    {
        var (client, bucket, _) = EnsureConfigured();
        return client.DeleteObjectAsync(bucket, filePath, cancellationToken);
    }

    public string GetFileUrl(string filePath)
    {
        var (_, bucket, endpoint) = EnsureConfigured();
        return $"{endpoint}/{bucket}/{Uri.EscapeDataString(filePath).Replace("%2F", "/", StringComparison.Ordinal)}";
    }

    private static string BuildStorageKey(string folder, string fileName)
    {
        var safeFolder = folder
            .Replace('\\', '/')
            .Split('/', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        var safeFileName = Path.GetFileName(fileName);

        return string.Join('/', safeFolder.Append(safeFileName));
    }

    private (IAmazonS3 Client, string Bucket, string Endpoint) EnsureConfigured()
    {
        if (_client != null && _bucket != null && _endpoint != null)
            return (_client, _bucket, _endpoint);

        var provider = _configuration["Storage:Provider"];
        _endpoint = GetRequired("Storage:Endpoint").TrimEnd('/');
        _bucket = GetRequired("Storage:Bucket");
        var accessKeyId = GetRequired("Storage:AccessKeyId");
        var secretAccessKey = GetRequired("Storage:SecretAccessKey");
        var region = GetRequired("Storage:Region");
        var forcePathStyle = _configuration.GetValue("Storage:ForcePathStyle", true);

        if (!string.Equals(provider, "RailwayS3", StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException("Storage:Provider must be configured as RailwayS3.");
        }

        var credentials = new BasicAWSCredentials(accessKeyId, secretAccessKey);
        var config = new AmazonS3Config
        {
            ServiceURL = _endpoint,
            AuthenticationRegion = region,
            ForcePathStyle = forcePathStyle
        };

        try
        {
            _client = new AmazonS3Client(credentials, config);
        }
        catch (Exception ex)
        {
            _logger.LogError(
                ex,
                "Failed to initialize Railway S3 client. Endpoint={Endpoint}, Bucket={Bucket}, Region={Region}",
                _endpoint,
                _bucket,
                region);
            throw new InvalidOperationException(
                "Storage client could not be initialized. Check Railway bucket endpoint, region, and credentials.",
                ex);
        }

        return (_client, _bucket, _endpoint);
    }

    private string GetRequired(string key) =>
        _configuration[key] ?? throw new InvalidOperationException($"{key} is not configured.");
}
