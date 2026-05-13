using Microsoft.AspNetCore.Identity;
using System.ComponentModel.DataAnnotations;





namespace MyFirstApiProject.Models
{
    public class TaskerItem
    {
        public int Id { get; set; }

        public string? UserId { get; set; }

        [Required(ErrorMessage = "Jede Aufgabe muss einen Namen haben")]
        public string? Name { get; set; }

        public bool isComplete { get; set; } = false;

        public virtual IdentityUser? User { get; set; }

    }

    public static class TaskerItemExtension
    {
        public static TaskerItemDTO ToDTO(this TaskerItem item) => new TaskerItemDTO
        {
            Id = item.Id,
            Name = item.Name,
            isComplete = item.isComplete
        };
    }
}
