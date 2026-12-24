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
    public partial class LoginForm : Form
    {
        public LoginForm()
        {
            InitializeComponent();
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            // данные из полей
            string login = txtLogin.Text.Trim();
            string password = txtPassword.Text;

            // заполнены ли поля
            if (string.IsNullOrWhiteSpace(login) ||
                string.IsNullOrWhiteSpace(password))
            {
                MessageBox.Show(
                    "Введите логин и пароль.",
                    "Авторизация",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning
                );

                return;
            }

            try
            {
                long userId;
                string fullName;

                // Проверяем пользователя в бд
                bool isAuthenticated = AuthService.Authenticate(
                    login,
                    password,
                    out userId,
                    out fullName
                );

                if (isAuthenticated)
                {
                    MessageBox.Show(
                        "Добро пожаловать, " + fullName + "!",
                        "Авторизация успешна",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Information
                    );

                    // Открываем главное окно
                    MainForm mainForm = new MainForm(userId, fullName);

                    this.Hide();

                    mainForm.FormClosed += (s, args) => this.Close();

                    mainForm.Show();
                }
                else
                {
                    MessageBox.Show(
                        "Неверный логин или пароль/учётная запись заблокирована.",
                        "Ошибка авторизации",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error
                    );

                    txtPassword.Clear();
                    txtPassword.Focus();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Не удалось выполнить авторизацию:\n" + ex.Message,
                    "Ошибка",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
            }
        }

        private void btnExit_Click(object sender, EventArgs e)
        {
            Application.Exit();

        }
    }
}
