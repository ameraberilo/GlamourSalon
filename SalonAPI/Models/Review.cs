using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class Review
{
    public int Id { get; set; }

    public int UserId { get; set; }

    public int StaffId { get; set; }

    public int AppointmentId { get; set; }

    public int Rating { get; set; }

    public string? Comment { get; set; }

    public DateTime? CreatedAt { get; set; }

    public virtual Appointment Appointment { get; set; } = null!;

    public virtual Staff Staff { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
