namespace Warsha.API.Application.Interfaces;

public interface IEmailService
{
    Task SendOtpAsync(string toEmail, string otpCode);
    Task SendEmailAsync(string toEmail, string subject, string htmlBody);
}
