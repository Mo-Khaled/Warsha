namespace Warsha.API.Application.Interfaces;

public sealed record FileUploadRequest(
    string Folder,
    string FileName,
    Stream Content,
    string? ContentType);

public interface IStorageService
{
    Task<string> UploadFileAsync(FileUploadRequest request, CancellationToken cancellationToken = default);

    Task<Stream> OpenReadAsync(string filePath, CancellationToken cancellationToken = default);

    Task DeleteFileAsync(string filePath, CancellationToken cancellationToken = default);

    string GetFileUrl(string filePath);
}
