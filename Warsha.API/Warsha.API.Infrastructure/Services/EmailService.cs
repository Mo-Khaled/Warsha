using MailKit.Net.Smtp;
using MailKit.Security;
using Microsoft.Extensions.Configuration;
using MimeKit;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class EmailService : IEmailService
{
    private readonly IConfiguration _configuration;

    public EmailService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public async Task SendOtpAsync(string toEmail, string otpCode)
    {
        var smtpHost = Environment.GetEnvironmentVariable("SMTP_HOST") ?? _configuration["Email:SmtpHost"]!;
        var smtpPort = int.Parse(Environment.GetEnvironmentVariable("SMTP_PORT") ?? _configuration["Email:SmtpPort"] ?? "465");
        var senderEmail = Environment.GetEnvironmentVariable("SMTP_SENDER_EMAIL") ?? _configuration["Email:SenderEmail"]!;
        var senderPassword = Environment.GetEnvironmentVariable("SMTP_SENDER_PASSWORD") ?? _configuration["Email:SenderPassword"]!;
        var senderName = Environment.GetEnvironmentVariable("SMTP_SENDER_NAME") ?? _configuration["Email:SenderName"] ?? "Warsha";

        var message = new MimeMessage();
        message.From.Add(new MailboxAddress(senderName, senderEmail));
        message.To.Add(MailboxAddress.Parse(toEmail));
        message.Subject = "Warsha - Email Verification Code";

        message.Body = new TextPart("html")
        {
            Text = $@"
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

        using var client = new SmtpClient();
        await client.ConnectAsync(smtpHost, smtpPort, SecureSocketOptions.SslOnConnect);
        await client.AuthenticateAsync(senderEmail, senderPassword);
        await client.SendAsync(message);
        await client.DisconnectAsync(true);
    }
}
