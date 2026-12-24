using System;
using Npgsql;

namespace ticket_system_prokect
{
    public class Database
    {
        private static string connectionString =
            "Host=localhost;" +
            "Port=5432;" +
            "Database=ticket_system_project;" +
            "Username=admin;" +
            "Password=123456;";

        public static NpgsqlConnection GetConnection()
        {
            return new NpgsqlConnection(connectionString);
        }

        public static string TestConnection()
        {
            using (NpgsqlConnection connection = GetConnection())
            {
                connection.Open();

                using (NpgsqlCommand command =
                    new NpgsqlCommand(
                        "SELECT current_database();",
                        connection))
                {
                    return command.ExecuteScalar().ToString();
                }
            }
        }
    }
}