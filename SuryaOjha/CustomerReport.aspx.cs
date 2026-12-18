
using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace SuryaOjha
{
    public partial class CustomerReport : System.Web.UI.Page
    {
        string cs = ConfigurationManager.ConnectionStrings["db"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadReport();
            }
        }

        // Search Customer Report
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadReport();
        }

        void LoadReport()
        {
            DateTime fromDate, toDate;

            bool hasFromDate = DateTime.TryParse(txtFromDate.Text, out fromDate);
            bool hasToDate = DateTime.TryParse(txtToDate.Text, out toDate);

            if (hasFromDate && hasToDate &&
                fromDate.Date > toDate.Date)
            {
                lblMessage.ForeColor = System.Drawing.Color.Red;
                lblMessage.Text = "From Date cannot be greater than To Date.";
                gvReport.DataSource = null;
                gvReport.DataBind();
                return;
            }

            string query = @"
                SELECT
                    c.CustomerID,
                    c.FirstName,
                    c.LastName,
                    c.DateOfBirth,
                    c.Gender,
                    a.AddressLine,
                    a.City,
                    a.State,
                    a.Pincode,
                    a.Country

                FROM dbo.Customers c

                INNER JOIN dbo.CustomerAddresses a
                ON c.CustomerKey = a.CustomerKey

                WHERE
                    (@FromDate IS NULL OR c.CreatedOn >= @FromDate)

                    AND
                    (@ToDate IS NULL OR c.CreatedOn < DATEADD(DAY, 1, @ToDate))

                    AND
                    (@CustomerID = '' OR c.CustomerID = @CustomerID)

                    AND
                    (@State = '' OR a.State LIKE '%' + @State + '%')

                    AND
                    (@City = '' OR a.City LIKE '%' + @City + '%')

                ORDER BY c.CustomerKey DESC";

            using (SqlConnection con = new SqlConnection(cs))
            {
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add("@FromDate", SqlDbType.Date).Value =
                        hasFromDate ? (object)fromDate.Date : DBNull.Value;

                    cmd.Parameters.Add("@ToDate", SqlDbType.Date).Value =
                        hasToDate ? (object)toDate.Date : DBNull.Value;

                    cmd.Parameters.Add("@CustomerID", SqlDbType.VarChar, 20).Value =
                        txtCustomerID.Text.Trim();

                    cmd.Parameters.Add("@State", SqlDbType.NVarChar, 80).Value =
                        txtState.Text.Trim();

                    cmd.Parameters.Add("@City", SqlDbType.NVarChar, 80).Value =
                        txtCity.Text.Trim();

                    DataTable dt = new DataTable();

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }

                    gvReport.DataSource = dt;
                    gvReport.DataBind();

                    lblMessage.ForeColor = System.Drawing.Color.Green;
                    lblMessage.Text = dt.Rows.Count + " record(s) found.";
                }
            }
        }

        // Reset Search
        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = "";
            txtToDate.Text = "";
            txtCustomerID.Text = "";
            txtState.Text = "";
            txtCity.Text = "";

            LoadReport();
        }
    }
}
