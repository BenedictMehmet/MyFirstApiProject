using System.ComponentModel.DataAnnotations;

namespace MyFirstApiProject.Models
{
    public class TaskerItemDTO
    {
        public int Id { get; set; }


        [Required(ErrorMessage = "Jede Aufgabe muss einen Namen haben")]
        public string? Name { get; set; }

        public bool isComplete { get; set; } = false;
    }
}
