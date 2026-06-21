using System.Net;
using System.Net.Mail;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class EmailService : IEmailService
{
    public async Task SendOtpAsync(string toEmail, string otpCode)
    {
        var smtpHost = Environment.GetEnvironmentVariable("SMTP_HOST") ?? "smtp.gmail.com";
        var smtpPort = int.Parse(Environment.GetEnvironmentVariable("SMTP_PORT") ?? "587");
        var senderEmail = Environment.GetEnvironmentVariable("SMTP_SENDER_EMAIL")
            ?? throw new InvalidOperationException("SMTP_SENDER_EMAIL is not configured.");
        var senderPassword = Environment.GetEnvironmentVariable("SMTP_SENDER_PASSWORD")
            ?? throw new InvalidOperationException("SMTP_SENDER_PASSWORD is not configured.");
        var senderName = Environment.GetEnvironmentVariable("SMTP_SENDER_NAME") ?? "Warsha";

        var message = new MailMessage
        {
            From = new MailAddress(senderEmail, senderName),
            Subject = "Warsha - Email Verification Code",
            IsBodyHtml = true,
            Body = $@"
                <div style='font-family: Arial, sans-serif; max-width: 400px; margin: 0 auto; padding: 20px;'>
                    <h2 style='color: #333;'>Warsha</h2>
                    <p>Your verification code is:</p>
                    <div style='background: #f5f5f5; padding: 15px; text-align: center; font-size: 32px; font-weight: bold; letter-spacing: 8px; border-radius: 8px;'>
                        {otpCode}
                    </div>
                    <p style='color: #666; font-size: 14px; margin-top: 15px;'>This code expires in 5 minutes.</p>
                    <p style='color: #999; font-size: 12px;'>If you did not request this code, please ignore this email.</p>
                </div>"
        };
        message.To.Add(toEmail);

        using var client = new SmtpClient(smtpHost, smtpPort)
        {
            Credentials = new NetworkCredential(senderEmail, senderPassword),
            EnableSsl = true
        };

        await client.SendMailAsync(message);
    }
}
