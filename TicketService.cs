using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using Npgsql;


namespace ticket_system_prokect
{
    public class TicketService
    {
        public static DataTable GetAllTickets()
        {
            DataTable table = new DataTable();

            string sql = @"
                SELECT
                    ticket.id AS ""ID"",
                    ticket.ticket_number AS ""Номер заявки"",
                    ticket.title AS ""Название"",
                    status.name AS ""Статус"",
                    priority.name AS ""Приоритет"",
                    CONCAT_WS(' ', author.last_name, author.first_name)
                        AS ""Автор"",
                    COALESCE(
                        CONCAT_WS(' ', assignee.last_name, assignee.first_name),
                        'Не назначен'
                    ) AS ""Исполнитель"",
                    ticket.created_at AS ""Дата создания"",
                    ticket.due_at AS ""Срок выполнения""
                FROM tickets AS ticket
                JOIN statuses AS status
                    ON status.id = ticket.status_id
                JOIN priorities AS priority
                    ON priority.id = ticket.priority_id
                JOIN users AS author
                    ON author.id = ticket.author_id
                LEFT JOIN users AS assignee
                    ON assignee.id = ticket.assignee_id
                ORDER BY ticket.created_at DESC;
            ";

            using (NpgsqlConnection connection = Database.GetConnection())
            {
                connection.Open();

                using (NpgsqlCommand command =
                    new NpgsqlCommand(sql, connection))
                {
                    using (NpgsqlDataAdapter adapter =
                        new NpgsqlDataAdapter(command))
                    {
                        adapter.Fill(table);
                    }
                }
            }

            return table;
        }
    }
}
