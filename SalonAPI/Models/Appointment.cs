using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class Appointment
{
    public int Id { get; set; }

    public int UserId { get; set; }

    public int StaffId { get; set; }

    public int ServiceId { get; set; }

    public DateTime AppointmentDate { get; set; }

    public string? Status { get; set; }

    public string? Notes { get; set; }

    public DateTime? CreatedAt { get; set; }

    public virtual ICollection<Payment> Payments { get; set; } = new List<Payment>();

    public virtual ICollection<Review> Reviews { get; set; } = new List<Review>();

    public virtual Service Service { get; set; } = null!;

    public virtual Staff Staff { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
