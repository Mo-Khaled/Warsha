namespace Warsha.API.Application.Interfaces;

public interface IStorageService
{
    Task<string> UploadFileAsync(string folder, string fileName, Stream fileStream);
    Task DeleteFileAsync(string filePath);
    string GetFileUrl(string filePath);
}
