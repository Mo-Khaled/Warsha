namespace Warsha.API.Application.Interfaces;

public sealed record UserProfilePhotoUpload(
    string FileName,
    long Length,
    Stream Content);

public interface IUserProfilePhotoService
{
    Task UploadAsync(Guid userId, UserProfilePhotoUpload upload, CancellationToken cancellationToken = default);
}
