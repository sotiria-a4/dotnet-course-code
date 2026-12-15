using DotnetAPI.Data;
using DotnetAPI.Dtos;
using DotnetAPI.Models;
using Microsoft.AspNetCore.Mvc;

namespace DotnetAPI.Controllers;

[ApiController] // add a tag this will give us built in functionality
[Route("[controller]")]
public class UserController : ControllerBase
{
    DataContextDapper _dapper;
    public UserController(IConfiguration config)
    {
        _dapper = new DataContextDapper(config);
    }

    [HttpGet("TestConnection")]
    public DateTime TestConnection()
    {
        return _dapper.LoadDataSingle<DateTime>("SELECT GETDATE()");
    }
    [HttpGet("GetUsers")]
    //  public IActionResult Test()
    public IEnumerable<User> GetUsers()
    {
        string sql = @"
            SELECT [UserId],
                [FirstName],
                [LastName],
                [Email],
                [Gender],
                [Active] 
            FROM TutorialAppSchema.Users";
        IEnumerable<User> users = _dapper.LoadData<User>(sql);
        return users;
        // string[] responseArray = new string[]
        // {
        //     "user1",
        //     "user2",

        // };
        // return responseArray;
    }
    [HttpGet("GetSingleUser/{userId}")]
    //  public IActionResult Test()
    public User GetSingleUser(int userId)
    {
        string sql = @"
            SELECT [UserId],
                [FirstName],
                [LastName],
                [Email],
                [Gender],
                [Active] 
            FROM TutorialAppSchema.Users
                WHERE UserId =" + userId.ToString(); //"7"
        User user = _dapper.LoadDataSingle<User>(sql);
        return user;
    }
    [HttpPut("EditUser")]
    public IActionResult EditUser(User user)
    {
        string sql = @"
        UPDATE TutorialAppSchema.Users
            SET [FirstName] = '" + user.FirstName +
                 "', [LastName] = '" + user.LastName +
                 "', [Email] = '" + user.Email +
                 "',[Gender] = '" + user.Gender +
                 "',[Active] = '" + user.Active +
             "' WHERE UserId = " + user.UserId;
        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Update User");

    }

    [HttpPost("AddUser")]
    public IActionResult AddUser(UserToAddDto user)
    {
        string sql = @"INSERT INTO TutorialAppSchema.Users(
            [FirstName],
            [LastName],
            [Email],
            [Gender],
            [Active] 
        ) VALUES (" +
                "'" + user.FirstName +
                 "',  '" + user.LastName +
                 "', '" + user.Email +
                 "', '" + user.Gender +
                 "', '" + user.Active +

        "')";

        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Add User");

    }

    [HttpDelete("DeleteUser/{userId}")]

    public IActionResult DeleteUser(int userId)
    {
        string sql = @"
        DELETE FROM TutorialAppSchema.Users
            WHERE UserId = " + userId.ToString();

        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Delete User");
    }

    [HttpGet("GetUsersSalary")]
    //  public IActionResult Test()
    public IEnumerable<UserSalary> GetUsersSalary()
    {
        string sql = @"
            SELECT [UserId],
                [Salary],
                [AvgSalary]
            FROM TutorialAppSchema.UserSalary";
        IEnumerable<UserSalary> userSalaries = _dapper.LoadData<UserSalary>(sql);
        return userSalaries;
    }

    [HttpGet("GetSingleUserSalary/{userId}")]
    //  public IActionResult Test()
    public UserSalary GetSingleUserSalary(int userId)
    {
        string sql = @"
            SELECT [UserId],
                [Salary],
                [AvgSalary]
            FROM TutorialAppSchema.UserSalary
                WHERE UserId =" + userId.ToString();
        UserSalary userSalary = _dapper.LoadDataSingle<UserSalary>(sql);
        return userSalary;
    }

    [HttpPut("EditUserSalary")]
    public IActionResult EditUserSalary(UserSalary userSalary)
    {
        string sql = @"
        UPDATE TutorialAppSchema.UserSalary
            SET [Salary] = '" + userSalary.Salary +
             "' WHERE UserId = " + userSalary.UserId;
        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Update User");
    }

    [HttpPost("AddUserSalary")]
    public IActionResult AddUserSalary(UserSalary userSalary)
    {
        string sql = @"
        INSERT INTO TutorialAppSchema.UserSalary(
            UserId,
            Salary
        ) VALUES (" + userSalary.UserId
            + ", " + userSalary.Salary
            + ")";


        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Add User Salary");
    }

    [HttpDelete("DeleteUserSalary/{userId}")]

    public IActionResult DeleteUserSalary(int userId)
    {
        string sql = @"
        DELETE FROM TutorialAppSchema.UserSalary
            WHERE UserId = " + userId.ToString();

        Console.WriteLine(sql);
        if (_dapper.ExecuteSql(sql))
        {
            return Ok();
        }
        throw new Exception("Fail to Delete UserSalary");
    }



}

// we have a route of the controlers name which in this case is going to be user