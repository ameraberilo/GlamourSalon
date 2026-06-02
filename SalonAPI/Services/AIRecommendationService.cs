using Microsoft.EntityFrameworkCore;
using SalonAPI.Models;

namespace SalonAPI.Services;

public class AiRecommendationService
{
    private readonly SalonContext _context;

    public AiRecommendationService(SalonContext context)
    {
        _context = context;
    }

    public async Task<List<DateTime>> GetAvailableTimeSlotsAsync(int staffId, int serviceId, DateTime date)
    {
        var service = await _context.Services.FindAsync(serviceId);
        if (service == null) return new List<DateTime>();

        var workingHours = await _context.WorkingHours
            .FirstOrDefaultAsync(w => w.StaffId == staffId && w.DayOfWeek == (int)date.DayOfWeek && w.IsWorkingDay == true);

        if (workingHours == null) return new List<DateTime>();

        var existingAppointments = await _context.Appointments
            .Where(a => a.StaffId == staffId &&
                        a.AppointmentDate.Date == date.Date &&
                        a.Status != "Cancelled")
            .Select(a => a.AppointmentDate)
            .ToListAsync();

        var slots = new List<DateTime>();
        var current = date.Date.Add(workingHours.StartTime.ToTimeSpan());
        var end = date.Date.Add(workingHours.EndTime.ToTimeSpan());

        while (current.AddMinutes(service.DurationMinutes) <= end)
        {
            bool isTaken = existingAppointments.Any(a =>
                current < a.AddMinutes(service.DurationMinutes) &&
                current.AddMinutes(service.DurationMinutes) > a);

            if (!isTaken)
                slots.Add(current);

            current = current.AddMinutes(30);
        }

        return slots;
    }

    public async Task<List<Service>> GetRecommendedServicesAsync(int userId)
    {
        var userAppointments = await _context.Appointments
            .Where(a => a.UserId == userId && a.Status == "Completed")
            .Include(a => a.Service)
            .ToListAsync();

        if (!userAppointments.Any())
        {
            return await _context.Services
                .Where(s => s.IsActive == true)
                .OrderBy(s => s.Price)
                .Take(3)
                .ToListAsync();
        }

        var serviceFrequency = userAppointments
            .GroupBy(a => a.ServiceId)
            .OrderByDescending(g => g.Count())
            .Select(g => g.Key)
            .ToList();

        var recommended = await _context.Services
            .Where(s => s.IsActive == true && !serviceFrequency.Contains(s.Id))
            .Take(3)
            .ToListAsync();

        if (recommended.Count < 3)
        {
            var topUsed = await _context.Services
                .Where(s => serviceFrequency.Contains(s.Id))
                .Take(3 - recommended.Count)
                .ToListAsync();
            recommended.AddRange(topUsed);
        }

        return recommended;
    }

    public async Task<string> GetBusiestHoursAnalysisAsync()
    {
        var appointments = await _context.Appointments
            .Where(a => a.Status != "Cancelled")
            .ToListAsync();

        if (!appointments.Any()) return "Nema dovoljno podataka za analizu.";

        var hourGroups = appointments
            .GroupBy(a => a.AppointmentDate.Hour)
            .OrderByDescending(g => g.Count())
            .Take(3)
            .Select(g => $"{g.Key}:00 ({g.Count()} termina)")
            .ToList();

        return "Najprometniji sati: " + string.Join(", ", hourGroups);
    }
}
