using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class EmailService : IEmailService
{
    private static readonly HttpClient HttpClient = new();

    public async Task SendOtpAsync(string toEmail, string otpCode)
    {
        var apiKey = Environment.GetEnvironmentVariable("RESEND_API_KEY")
            ?? throw new InvalidOperationException("RESEND_API_KEY environment variable is not set.");

        var senderEmail = Environment.GetEnvironmentVariable("RESEND_SENDER_EMAIL") ?? "onboarding@resend.dev";
        var senderName = Environment.GetEnvironmentVariable("RESEND_SENDER_NAME") ?? "Warsha";

        var payload = new
        {
            from = $"{senderName} <{senderEmail}>",
            to = new[] { toEmail },
            subject = "Warsha - Email Verification Code",
            html = $@"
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

        var json = JsonSerializer.Serialize(payload);
        var request = new HttpRequestMessage(HttpMethod.Post, "https://api.resend.com/emails")
        {
            Content = new StringContent(json, Encoding.UTF8, "application/json")
        };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);

        var response = await HttpClient.SendAsync(request);

        if (!response.IsSuccessStatusCode)
        {
            var errorBody = await response.Content.ReadAsStringAsync();
            throw new InvalidOperationException($"Failed to send email via Resend: {response.StatusCode} - {errorBody}");
        }
    }
}
