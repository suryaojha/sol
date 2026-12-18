
using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace SuryaOjha
{
    public partial class CustomerData : System.Web.UI.Page
    {
        string cs = ConfigurationManager.ConnectionStrings["db"].ConnectionString;

        // Store multiple addresses
        DataTable Addresses
        {
            get
            {
                if (ViewState["Addresses"] == null)
                {
                    DataTable dt = new DataTable();

                    dt.Columns.Add("Address");
                    dt.Columns.Add("City");
                    dt.Columns.Add("State");
                    dt.Columns.Add("Pincode");
                    dt.Columns.Add("Country");

                    ViewState["Addresses"] = dt;
                }

                return (DataTable)ViewState["Addresses"];
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ShowNextCustomerID();
                BindAddress();
            }
        }

        // Generate next Customer ID
        void ShowNextCustomerID()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                string query = @"
                    SELECT ISNULL(MAX(CustomerKey), 0) + 1
                    FROM dbo.Customers";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    int nextID = Convert.ToInt32(cmd.ExecuteScalar());

                    txtCustomerID.Text = "CUST" + nextID.ToString("D6");
                }
            }
        }

        // Bind address GridView
        void BindAddress()
        {
            gvAddress.DataSource = Addresses;
            gvAddress.DataBind();
        }

        // Add Address
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            if (txtAddress.Text.Trim() == "" ||
                txtCity.Text.Trim() == "" ||
                txtState.Text.Trim() == "" ||
                txtPincode.Text.Trim() == "")
            {
                lblMessage.Text = "Please enter all address details.";
                return;
            }

            Addresses.Rows.Add(
                txtAddress.Text.Trim(),
                txtCity.Text.Trim(),
                txtState.Text.Trim(),
                txtPincode.Text.Trim(),
                txtCountry.Text.Trim() == "" ? "India" : txtCountry.Text.Trim()
            );

            BindAddress();

            txtAddress.Text = "";
            txtCity.Text = "";
            txtState.Text = "";
            txtPincode.Text = "";
            txtCountry.Text = "India";

            lblMessage.Text = "";
        }

        // Remove Address
        protected void gvAddress_RowCommand(object sender,
            System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName == "RemoveRow")
            {
                int index = Convert.ToInt32(e.CommandArgument);

                if (index >= 0 && index < Addresses.Rows.Count)
                {
                    Addresses.Rows.RemoveAt(index);
                }

                BindAddress();
            }
        }

        // Save Customer
        protected void btnSave_Click(object sender, EventArgs e)
        {
            DateTime dob;

            if (txtFirstName.Text.Trim() == "" ||
                txtLastName.Text.Trim() == "")
            {
                lblMessage.Text = "Enter First Name and Last Name.";
                return;
            }

            if (!DateTime.TryParse(txtDOB.Text, out dob) ||
                dob.Date > DateTime.Today)
            {
                lblMessage.Text = "Enter a valid Date of Birth.";
                return;
            }

            if (ddlGender.SelectedValue == "")
            {
                lblMessage.Text = "Please select Gender.";
                return;
            }

            if (Addresses.Rows.Count == 0)
            {
                lblMessage.Text = "Please add at least one address.";
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tr = con.BeginTransaction();

                try
                {
                    int customerKey;
                    string customerID;

                    // Insert Customer
                    string query = @"
                        INSERT INTO dbo.Customers
                        (FirstName, LastName, DateOfBirth, Gender)

                        OUTPUT INSERTED.CustomerKey, INSERTED.CustomerID

                        VALUES
                        (@FirstName, @LastName, @DOB, @Gender)";

                    using (SqlCommand cmd = new SqlCommand(query, con, tr))
                    {
                        cmd.Parameters.Add("@FirstName", SqlDbType.NVarChar, 50).Value =
                            txtFirstName.Text.Trim();

                        cmd.Parameters.Add("@LastName", SqlDbType.NVarChar, 50).Value =
                            txtLastName.Text.Trim();

                        cmd.Parameters.Add("@DOB", SqlDbType.Date).Value = dob.Date;

                        cmd.Parameters.Add("@Gender", SqlDbType.VarChar, 10).Value =
                            ddlGender.SelectedValue;

                        using (SqlDataReader dr = cmd.ExecuteReader())
                        {
                            dr.Read();

                            customerKey = Convert.ToInt32(dr["CustomerKey"]);
                            customerID = dr["CustomerID"].ToString();
                        }
                    }

                    // Insert Multiple Addresses
                    foreach (DataRow row in Addresses.Rows)
                    {
                        string addressQuery = @"
                            INSERT INTO dbo.CustomerAddresses
                            (CustomerKey, AddressLine, City, State, Pincode, Country)

                            VALUES
                            (@CustomerKey, @Address, @City, @State, @Pincode, @Country)";

                        using (SqlCommand cmd = new SqlCommand(addressQuery, con, tr))
                        {
                            cmd.Parameters.Add("@CustomerKey", SqlDbType.Int).Value =
                                customerKey;

                            cmd.Parameters.Add("@Address", SqlDbType.NVarChar, 200).Value =
                                row["Address"];

                            cmd.Parameters.Add("@City", SqlDbType.NVarChar, 80).Value =
                                row["City"];

                            cmd.Parameters.Add("@State", SqlDbType.NVarChar, 80).Value =
                                row["State"];

                            cmd.Parameters.Add("@Pincode", SqlDbType.VarChar, 10).Value =
                                row["Pincode"];

                            cmd.Parameters.Add("@Country", SqlDbType.NVarChar, 80).Value =
                                row["Country"];

                            cmd.ExecuteNonQuery();
                        }
                    }

                    // Commit Transaction
                    tr.Commit();

                    lblMessage.ForeColor = System.Drawing.Color.Green;
                    lblMessage.Text = "Customer saved successfully! ID: " + customerID;

                    ClearForm();

                    // Generate next ID
                    ShowNextCustomerID();
                }
                catch (Exception ex)
                {
                    tr.Rollback();

                    lblMessage.ForeColor = System.Drawing.Color.Red;
                    lblMessage.Text = "Error: " + ex.Message;
                }
            }
        }

        // Clear Form
        void ClearForm()
        {
            txtFirstName.Text = "";
            txtLastName.Text = "";
            txtDOB.Text = "";

            ddlGender.SelectedIndex = 0;

            txtAddress.Text = "";
            txtCity.Text = "";
            txtState.Text = "";
            txtPincode.Text = "";
            txtCountry.Text = "India";

            Addresses.Clear();
            BindAddress();
        }

        // Reset Button
        protected void btnReset_Click(object sender, EventArgs e)
        {
            ClearForm();

            ShowNextCustomerID();

            lblMessage.Text = "";
        }
    }
}
