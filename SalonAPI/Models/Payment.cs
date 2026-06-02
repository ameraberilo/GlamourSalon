using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class Payment
{
    public int Id { get; set; }

    public int AppointmentId { get; set; }

    public decimal Amount { get; set; }

    public DateTime? PaymentDate { get; set; }

    public string PaymentMethod { get; set; } = null!;

    public string? Status { get; set; }

    public virtual Appointment Appointment { get; set; } = null!;
}
