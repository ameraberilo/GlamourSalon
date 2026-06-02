using MailKit.Net.Smtp;
using MimeKit;

namespace SalonAPI.Services;

public class EmailService
{
    private readonly IConfiguration _config;

    public EmailService(IConfiguration config)
    {
        _config = config;
    }

    public async Task SendEmailAsync(string toEmail, string subject, string body)
    {
        var email = new MimeMessage();
        email.From.Add(MailboxAddress.Parse(_config["Email:From"]));
        email.To.Add(MailboxAddress.Parse(toEmail));
        email.Subject = subject;
        email.Body = new TextPart("html") { Text = body };

        using var smtp = new SmtpClient();
        await smtp.ConnectAsync(_config["Email:SmtpHost"], int.Parse(_config["Email:SmtpPort"]!), false);
        await smtp.AuthenticateAsync(_config["Email:Username"], _config["Email:Password"]);
        await smtp.SendAsync(email);
        await smtp.DisconnectAsync(true);
    }

    public async Task SendTwoFactorCodeAsync(string toEmail, string code)
    {
        var body = $@"
            <h2>Verifikacijski kod</h2>
            <p>Vas kod za prijavu je: <strong>{code}</strong></p>
            <p>Kod istice za 10 minuta.</p>";

        await SendEmailAsync(toEmail, "2FA Kod - Salon", body);
    }

    public async Task SendVerificationEmailAsync(string toEmail, string token)
    {
        var body = $@"
        <h2>Dobrodosli u Salon!</h2>
        <p>Kliknite na link da verifikujete email:</p>
        <a href='https://localhost:7296/api/Auth/VerifyEmail?token={token}'>Verifikuj Email</a>";

        await SendEmailAsync(toEmail, "Verifikacija emaila - Salon", body);
    }
}
