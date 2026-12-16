namespace DotnetAPI.Data
{
    public interface IUserRepository
    {
        // call methods without body.
        public bool SaveChanges();
        public void AddEntity<T>(T entityToAdd);
        public void RemoveEntity<T>(T entityToRemove);
    }
}