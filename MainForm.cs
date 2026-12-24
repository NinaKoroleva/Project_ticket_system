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
    public partial class MainForm : Form
    {
        private long currentUserId;
        private string currentUserName;

        public MainForm(long userId, string fullName)
        {
            InitializeComponent();

            currentUserId = userId;
            currentUserName = fullName;

            lblWelcome.Text = "Добро пожаловать, " + currentUserName + "!";

            this.Load += MainForm_Load;
        }
        private void MainForm_Load(object sender, System.EventArgs e)
        {
            LoadTickets();
        }
        private void LoadTickets()
        {
            try
            {
                dgvTickets.DataSource = TicketService.GetAllTickets();
            }
            catch (System.Exception ex)
            {
                MessageBox.Show(
                    "Не удалось загрузить заявки:\n" + ex.Message,
                    "Ошибка",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
            }
        }

        private void btnLogout_Click(object sender, EventArgs e)
        {
            DialogResult result = MessageBox.Show(
                "Вы действительно хотите выйти из аккаунта?",
                "Выход",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Question
            );

            if (result == DialogResult.Yes)
            {
                Application.Restart();
            }
        }

        private void btnLogout_Click_1(object sender, EventArgs e)
        {

        }
    }
}
