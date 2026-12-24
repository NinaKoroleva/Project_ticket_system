using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Npgsql;

namespace ticket_system_prokect
{
    public class AuthService
    {
        // Установка пароля пользователю
        public static int SetPassword(string login, string password)
        {
            string passwordHash = PasswordHasher.HashPassword(password);

            using (NpgsqlConnection connection = Database.GetConnection())
            {
                connection.Open();

                string sql = @"
                    UPDATE users
                    SET password_hash = @passwordHash
                    WHERE login = @login;";

                using (NpgsqlCommand command =
                    new NpgsqlCommand(sql, connection))
                {
                    command.Parameters.AddWithValue(
                        "@passwordHash", passwordHash);

                    command.Parameters.AddWithValue(
                        "@login", login);

                    return command.ExecuteNonQuery();
                }
            }
        }

        // Проверка логина и пароля
        public static bool Authenticate(
            string login,
            string password,
            out long userId,
            out string fullName)
        {
            userId = 0;
            fullName = "";

            string passwordHash;
            bool isActive;

            using (NpgsqlConnection connection = Database.GetConnection())
            {
                connection.Open();

                string sql = @"
                    SELECT id, password_hash, is_active,
                           last_name, first_name
                    FROM users
                    WHERE login = @login;";

                using (NpgsqlCommand command =
                    new NpgsqlCommand(sql, connection))
                {
                    command.Parameters.AddWithValue("@login", login);

                    using (NpgsqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                            return false;

                        userId = reader.GetInt64(0);
                        passwordHash = reader.GetString(1);
                        isActive = reader.GetBoolean(2);

                        fullName = reader.GetString(3) + " " +
                                   reader.GetString(4);
                    }
                }
            }

            if (!isActive)
                return false;

            return PasswordHasher.VerifyPassword(
                password,
                passwordHash);
        }
    }
}
