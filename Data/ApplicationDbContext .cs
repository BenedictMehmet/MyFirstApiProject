using Microsoft.AspNetCore.Identity;
// Enthält das ASP.NET-Core-Identity-System zur Benutzerverwaltung.

using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
// Stellt Identity-spezifische Funktionen für Entity Framework Core bereit.

using Microsoft.EntityFrameworkCore;
// Wird für den Datenzugriff mit Entity Framework Core verwendet.

using MyFirstApiProject.Models;
// Referenz auf die im Projekt verwendeten Modelle.


namespace MyFirstApiProject.Data
{
    public class ApplicationDbContext (DbContextOptions<ApplicationDbContext> options) : IdentityDbContext<IdentityUser>(options)
    {
        public DbSet<TaskerItem> TaskerItems { get; set; }

    }
}
