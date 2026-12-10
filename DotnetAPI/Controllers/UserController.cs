using Microsoft.AspNetCore.Mvc;

namespace DotnetAPI.Controllers;

[ApiController] // add a tag this will give us built in functionality
[Route("[controller]")]
public class UserController : ControllerBase
{
    public UserController()
    {

    }


    [HttpGet("GetUsers/{testValue}")]
    //  public IActionResult Test()
    public string[] GetUsers(string testValue)
    {
        string[] responseArray = new string[]
        {
            "test1",
            "test2",
            testValue
        };
        return responseArray;
    }
}

// we have a route of the controlers name which in this case is going to be user