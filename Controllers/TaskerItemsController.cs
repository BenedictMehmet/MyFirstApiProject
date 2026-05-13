using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MyFirstApiProject.Data;
using MyFirstApiProject.Models;

namespace MyFirstApiProject.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class TaskerItemsController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly UserManager<IdentityUser> _userManager;

        private string? UserId => _userManager.GetUserId(User);

        public TaskerItemsController(ApplicationDbContext context, UserManager<IdentityUser> userManager)
        {
            _context = context;
            _userManager = userManager;
        }

        // GET: api/TaskerItems
        [Authorize]
        [HttpGet]
        public async Task<ActionResult<IEnumerable<TaskerItemDTO>>> GetTaskerItems()
        {
            return await _context.TaskerItems
                                                .Where(t => t.UserId == UserId )
                                                .Select(t => t.ToDTO())
                                                .ToListAsync();
        }

        // GET: api/TaskerItems/5
        [Authorize]
        [HttpGet("{id}")]
        public async Task<ActionResult<TaskerItemDTO>> GetTaskerItem(int id)
        {
            var taskerItem = await _context.TaskerItems.FirstOrDefaultAsync(t => t.UserId == UserId && t.Id == id);

            if (taskerItem == null)
            {
                return NotFound();
            }

            return taskerItem.ToDTO();
        }

        // PUT: api/TaskerItems/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [Authorize]
        [HttpPut("{id}")]
        public async Task<IActionResult> PutTaskerItem(int id, TaskerItemDTO taskerItemDTO)
        {
            if (id != taskerItemDTO.Id)
            {
                return BadRequest();
            }

            var taskerItem = await _context.TaskerItems
                                .FirstOrDefaultAsync(t => t.UserId == UserId && t.Id == id);

            //_context.Entry(taskerItemDTO).State = EntityState.Modified;

            if(taskerItem == null)
            {
                return NotFound();
            }
            else
            {
                taskerItem.Name = taskerItemDTO.Name;
                taskerItem.isComplete = taskerItemDTO.isComplete;
            }

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException) when (!TaskerItemExists(id))
            {
                return NotFound();
            }

            return NoContent();
        }

        // POST: api/TaskerItems
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [Authorize]
        [HttpPost]
        public async Task<ActionResult<TaskerItem>> PostTaskerItem(TaskerItemDTO taskerItemDTO)
        {

            var taskerItem = new TaskerItem
            {
                Name = taskerItemDTO.Name,
                isComplete = taskerItemDTO.isComplete,
                UserId = UserId
            };

            _context.TaskerItems.Add(taskerItem);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetTaskerItem", new { id = taskerItem.Id }, taskerItem);
        }

        // DELETE: api/TaskerItems/5
        [Authorize]
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteTaskerItem(int id)
        {
            var taskerItem = await _context.TaskerItems
                            .FirstOrDefaultAsync(t => t.UserId == UserId && t.Id == id);


            //var taskerItem = await _context.TaskerItems.FindAsync(id);

            if (taskerItem == null)
            {
                return NotFound();
            }

            _context.TaskerItems.Remove(taskerItem);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool TaskerItemExists(int id)
        {
            return _context.TaskerItems.Any(e => e.Id == id && e.UserId == UserId);
        }
    }
}
