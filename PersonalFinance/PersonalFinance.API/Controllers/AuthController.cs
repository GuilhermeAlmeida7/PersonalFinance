using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
namespace PersonalFinance.API.Controllers;

[Authorize]
[Route("api/auth")]

[ApiController]
public class AuthController : ControllerBase
{
    public AuthController()
    {
    }
    [HttpGet("userId")]
    public IActionResult ObterTokenUsuario()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? User.FindFirstValue("sub");
        if (userId == null)
        {
            return Unauthorized();
        }
        return Ok(new { UserId = userId });
    }
}