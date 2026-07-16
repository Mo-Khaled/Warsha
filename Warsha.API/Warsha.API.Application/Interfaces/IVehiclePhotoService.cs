namespace Warsha.API.Application.Interfaces;

public sealed record VehiclePhotoUpload(
    string FileName,
    long Length,
    Stream Content);

public enum VehiclePhotoAccessScope
{
    Owner,
    AnyVehicle
}

public interface IVehiclePhotoService
{
    Task UploadAsync(Guid vehicleId, Guid actorUserId, VehiclePhotoAccessScope accessScope, VehiclePhotoUpload upload, CancellationToken cancellationToken = default);
    Task DeleteAsync(Guid vehicleId, Guid actorUserId, VehiclePhotoAccessScope accessScope, CancellationToken cancellationToken = default);
}
