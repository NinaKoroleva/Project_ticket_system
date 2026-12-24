using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace ticket_system_prokect
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void btnTestConnection_Click(object sender, EventArgs e)
        {
            try
            {
                string databaseName = Database.TestConnection();

 /*               int updated = AuthService.SetPassword("ivanov", "Test123.");

                MessageBox.Show(
                    updated == 1
                        ? "Тестовый пароль успешно установлен!"
                        : "Пользователь ivanov не найден."
  */             

                MessageBox.Show(
                    "Подключение успешно!\n" +
                    "База данных: " + databaseName,
                    "Успешно",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information  
                );
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Ошибка подключения:\n" + ex.Message,
                    "Ошибка",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
            }
        }
    }
}
