using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.Script.Serialization;
using System.Web.UI.WebControls;

namespace SuryaOjha
{
    public partial class PurchaseOrder : System.Web.UI.Page
    {
        string cs = ConfigurationManager.ConnectionStrings["po"].ConnectionString;

        protected string ItemsJson = "[]";
        protected string VendorsJson = "[]";
        protected string DeliveryJson = "[]";
        protected string RowsJson = "[]";

        string[] fields =
        {
            "ItemID", "ListRate", "DiscPer", "Qty", "Remarks", "TolerancePer", "RequisitionNo",
            "IndentNo", "QuotationNo", "JobNo", "Grade", "DeliveryDate"
        };

        protected void Page_Init(object sender, EventArgs e)
        {
            VendorsJson = LoadMaster(ddlVendor, "dbo.VendorMaster_List");
            DeliveryJson = LoadMaster(ddlDelivery, "dbo.DeliveryMaster_List");
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            LoadItems();

            if (IsPostBack)
            {
                RowsJson = new JavaScriptSerializer().Serialize(PostedRows());
            }
            else
            {
                ClearForm();
                BindList();
            }
        }

        string LoadMaster(DropDownList list, string procedure)
        {
            DataTable dt = GetData(procedure).Tables[0];
            var rows = new List<object>();

            list.DataSource = dt;
            list.DataBind();

            foreach (DataRow row in dt.Rows)
            {
                rows.Add(new { ID = row["ID"], Address = row["Address"].ToString(), GSTNo = row["GSTNo"].ToString() });
            }

            return new JavaScriptSerializer().Serialize(rows);
        }

        void LoadItems()
        {
            var items = new List<object>();

            foreach (DataRow row in GetData("dbo.ItemMaster_List").Tables[0].Rows)
            {
                items.Add(new
                {
                    ID = row["ItemID"],
                    Name = row["ItemName"],
                    HSNCode = row["HSNCode"],
                    TaxRate = row["TaxRate"],
                    UOM = row["UOM"]
                });
            }

            ItemsJson = new JavaScriptSerializer().Serialize(items);
        }

        List<Dictionary<string, string>> PostedRows()
        {
            var rows = new List<Dictionary<string, string>>();
            string[] ids = Request.Form.GetValues("ItemID") ?? new string[0];

            for (int i = 0; i < ids.Length; i++)
            {
                var row = new Dictionary<string, string>();

                foreach (string field in fields)
                {
                    string[] values = Request.Form.GetValues(field);
                    row[field] = values != null && i < values.Length ? values[i].Trim() : "";
                }

                rows.Add(row);
            }

            return rows;
        }

        void BindList()
        {
            gvPO.DataSource = GetData("dbo.PurchaseOrder_List");
            gvPO.DataBind();
        }

        DataSet GetData(string procedure, int poId = 0)
        {
            using (SqlConnection con = new SqlConnection(cs))
            using (SqlCommand cmd = new SqlCommand(procedure, con))
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                if (poId > 0)
                {
                    cmd.Parameters.Add("@POID", SqlDbType.Int).Value = poId;
                }

                DataSet ds = new DataSet();
                da.Fill(ds);
                return ds;
            }
        }

        DataTable ReadItems()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("SeqNo", typeof(int));
            dt.Columns.Add("ItemID", typeof(int));
            dt.Columns.Add("ListRate", typeof(decimal));
            dt.Columns.Add("DiscPer", typeof(decimal));
            dt.Columns.Add("Qty", typeof(decimal));
            dt.Columns.Add("Remarks");
            dt.Columns.Add("TolerancePer", typeof(decimal));
            dt.Columns.Add("RequisitionNo");
            dt.Columns.Add("IndentNo");
            dt.Columns.Add("QuotationNo");
            dt.Columns.Add("JobNo");
            dt.Columns.Add("Grade");
            dt.Columns.Add("DeliveryDate", typeof(DateTime));

            foreach (var row in PostedRows())
            {
                int itemId;
                decimal listRate, discPer, qty, tolerance;

                if (!int.TryParse(row["ItemID"], out itemId) ||
                    !ReadNumber(row["ListRate"], out listRate) ||
                    !ReadNumber(row["DiscPer"] == "" ? "0" : row["DiscPer"], out discPer) ||
                    !ReadNumber(row["Qty"], out qty) ||
                    !ReadNumber(row["TolerancePer"] == "" ? "0" : row["TolerancePer"], out tolerance) ||
                    listRate < 0 || discPer < 0 || discPer > 100 || qty <= 0 || tolerance < 0 || tolerance > 100)
                {
                    return null;
                }

                dt.Rows.Add(dt.Rows.Count + 1, itemId, listRate, discPer, qty,
                    TextValue(row["Remarks"]),
                    row["TolerancePer"] == "" ? (object)DBNull.Value : tolerance,
                    TextValue(row["RequisitionNo"]),
                    TextValue(row["IndentNo"]),
                    TextValue(row["QuotationNo"]),
                    TextValue(row["JobNo"]),
                    TextValue(row["Grade"]),
                    DateValue(row["DeliveryDate"]));
            }

            return dt;
        }

        bool ReadNumber(string text, out decimal number)
        {
            return decimal.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out number);
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            DateTime poDate, validTill;
            decimal exchangeRate;

            if (ddlVendor.SelectedValue == "" || ddlDelivery.SelectedValue == "" ||
                txtPaymentTerm.Text.Trim() == "" || txtEntryBy.Text.Trim() == "" ||
                !DateTime.TryParse(txtPODate.Text, out poDate) ||
                !DateTime.TryParse(txtValidTill.Text, out validTill))
            {
                lblMessage.Text = "Enter Date, Valid Till, Vendor, Del. At, Payment Term and Entry By.";
                return;
            }

            if (!ReadNumber(txtExchangeRate.Text, out exchangeRate) || exchangeRate <= 0)
            {
                lblMessage.Text = "Enter a valid currency rate.";
                return;
            }

            DataTable items = ReadItems();

            if (items == null || items.Rows.Count == 0)
            {
                lblMessage.Text = "Enter valid item, qty and rate in every row.";
                return;
            }

            int poId = Convert.ToInt32(hfPOID.Value);
            string poNo = txtPONO.Text;

            try
            {
                using (SqlConnection con = new SqlConnection(cs))
                using (SqlCommand cmd = new SqlCommand())
                {
                    cmd.Connection = con;
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandText = poId == 0 ? "dbo.PurchaseOrder_Insert" : "dbo.PurchaseOrder_Update";

                    SqlParameter id = cmd.Parameters.Add("@POID", SqlDbType.Int);
                    id.Value = poId;

                    if (poId == 0)
                    {
                        id.Direction = ParameterDirection.Output;
                        cmd.Parameters.Add("@PONO", SqlDbType.VarChar, 30).Direction = ParameterDirection.Output;
                    }

                    cmd.Parameters.Add("@PODate", SqlDbType.Date).Value = poDate;
                    cmd.Parameters.Add("@ValidTill", SqlDbType.Date).Value = validTill;
                    cmd.Parameters.Add("@EstDate", SqlDbType.Date).Value = DateValue(txtEstDate.Text);
                    cmd.Parameters.Add("@BranchName", SqlDbType.NVarChar, 100).Value = ddlBranchName.SelectedValue;
                    cmd.Parameters.Add("@POType", SqlDbType.VarChar, 30).Value = ddlPOType.SelectedValue;
                    cmd.Parameters.Add("@TaxType", SqlDbType.VarChar, 30).Value = ddlTaxType.SelectedValue;
                    cmd.Parameters.Add("@Currency", SqlDbType.VarChar, 3).Value = ddlCurrency.SelectedValue;
                    SqlParameter rate = cmd.Parameters.Add("@ExchangeRate", SqlDbType.Decimal);
                    rate.Precision = 18;
                    rate.Scale = 4;
                    rate.Value = exchangeRate;
                    cmd.Parameters.Add("@VendorID", SqlDbType.Int).Value = Convert.ToInt32(ddlVendor.SelectedValue);
                    cmd.Parameters.Add("@DeliveryID", SqlDbType.Int).Value = Convert.ToInt32(ddlDelivery.SelectedValue);
                    cmd.Parameters.Add("@PaymentTerm", SqlDbType.NVarChar, 100).Value = txtPaymentTerm.Text.Trim();
                    cmd.Parameters.Add("@RefNo", SqlDbType.VarChar, 30).Value = TextValue(txtRefNo.Text);
                    cmd.Parameters.Add("@RefDate", SqlDbType.Date).Value = DateValue(txtRefDate.Text);
                    cmd.Parameters.Add("@Department", SqlDbType.NVarChar, 50).Value = TextValue(txtDepartment.Text);
                    cmd.Parameters.Add("@FreightType", SqlDbType.VarChar, 20).Value = TextValue(ddlFreightType.SelectedValue);
                    cmd.Parameters.Add("@Remarks", SqlDbType.NVarChar, 500).Value = TextValue(txtRemarks.Text);
                    cmd.Parameters.Add("@Status", SqlDbType.VarChar, 10).Value = ddlStatus.SelectedValue;
                    cmd.Parameters.Add("@EntryBy", SqlDbType.NVarChar, 50).Value = txtEntryBy.Text.Trim();

                    SqlParameter table = cmd.Parameters.Add("@Items", SqlDbType.Structured);
                    table.TypeName = "dbo.POItemType";
                    table.Value = items;

                    con.Open();
                    cmd.ExecuteNonQuery();

                    if (poId == 0)
                    {
                        poNo = cmd.Parameters["@PONO"].Value.ToString();
                    }
                }
            }
            catch (SqlException ex)
            {
                lblMessage.Text = Server.HtmlEncode(ex.Errors[0].Message);
                return;
            }

            ClearForm();
            BindList();
            lblMessage.Text = "Purchase Order " + poNo + (poId == 0 ? " saved." : " updated.");
        }

        protected void btnNew_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        protected void gvPO_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int poId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditPO")
            {
                LoadPO(poId);
            }
            else if (e.CommandName == "DeletePO")
            {
                DeletePO(poId);
            }
        }

        void LoadPO(int poId)
        {
            DataSet ds = GetData("dbo.PurchaseOrder_GetById", poId);

            if (ds.Tables[0].Rows.Count == 0)
            {
                BindList();
                lblMessage.Text = "Purchase Order not found.";
                return;
            }

            DataRow po = ds.Tables[0].Rows[0];

            hfPOID.Value = poId.ToString();
            txtPONO.Text = po["PONO"].ToString();
            txtPODate.Text = DateText(po["PODate"]);
            txtValidTill.Text = DateText(po["ValidTill"]);
            txtEstDate.Text = DateText(po["EstDate"]);
            SelectValue(ddlBranchName, po["BranchName"].ToString());
            ddlPOType.SelectedValue = po["POType"].ToString();
            ddlTaxType.SelectedValue = po["TaxType"].ToString();
            ddlCurrency.SelectedValue = po["Currency"].ToString();
            txtExchangeRate.Text = Convert.ToString(po["ExchangeRate"], CultureInfo.InvariantCulture);
            ddlVendor.SelectedValue = po["VendorID"].ToString();
            ddlDelivery.SelectedValue = po["DeliveryID"].ToString();
            txtPaymentTerm.Text = po["PaymentTerm"].ToString();
            txtRefNo.Text = po["RefNo"].ToString();
            txtRefDate.Text = DateText(po["RefDate"]);
            txtDepartment.Text = po["Department"].ToString();
            ddlFreightType.SelectedValue = po["FreightType"].ToString();
            txtRemarks.Text = po["Remarks"].ToString();
            ddlStatus.SelectedValue = po["Status"].ToString();
            txtEntryBy.Text = po["EntryBy"].ToString();
            lblMessage.Text = "";

            var rows = new List<Dictionary<string, string>>();

            foreach (DataRow item in ds.Tables[1].Rows)
            {
                var row = new Dictionary<string, string>();

                foreach (string field in fields)
                {
                    row[field] = field == "DeliveryDate"
                        ? DateText(item[field])
                        : Convert.ToString(item[field], CultureInfo.InvariantCulture);
                }

                rows.Add(row);
            }

            RowsJson = new JavaScriptSerializer().Serialize(rows);
        }

        void DeletePO(int poId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            using (SqlCommand cmd = new SqlCommand("dbo.PurchaseOrder_Delete", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@POID", SqlDbType.Int).Value = poId;

                con.Open();
                cmd.ExecuteNonQuery();
            }

            if (hfPOID.Value == poId.ToString())
            {
                ClearForm();
            }

            BindList();
            lblMessage.Text = "Purchase Order deleted.";
        }

        void ClearForm()
        {
            hfPOID.Value = "0";
            txtPONO.Text = NextNo();
            txtPODate.Text = DateTime.Today.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
            txtValidTill.Text = "";
            txtEstDate.Text = "";
            ddlBranchName.SelectedIndex = 0;
            ddlPOType.SelectedIndex = 0;
            ddlTaxType.SelectedIndex = 0;
            ddlCurrency.SelectedIndex = 0;
            txtExchangeRate.Text = "1.0000";
            ddlVendor.SelectedIndex = 0;
            ddlDelivery.SelectedIndex = 0;
            txtPaymentTerm.Text = "";
            txtRefNo.Text = "";
            txtRefDate.Text = "";
            txtDepartment.Text = "";
            ddlFreightType.SelectedIndex = 0;
            txtRemarks.Text = "";
            ddlStatus.SelectedIndex = 0;
            txtEntryBy.Text = "";
            lblMessage.Text = "";
            RowsJson = "[]";
        }

        string NextNo()
        {
            using (SqlConnection con = new SqlConnection(cs))
            using (SqlCommand cmd = new SqlCommand("dbo.PurchaseOrder_NextNo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@PODate", SqlDbType.Date).Value = DateTime.Today;
                cmd.Parameters.Add("@PONO", SqlDbType.VarChar, 30).Direction = ParameterDirection.Output;

                con.Open();
                cmd.ExecuteNonQuery();
                return cmd.Parameters["@PONO"].Value.ToString();
            }
        }

        void SelectValue(DropDownList list, string value)
        {
            if (list.Items.FindByValue(value) == null)
            {
                list.Items.Add(value);
            }

            list.SelectedValue = value;
        }

        object TextValue(string text)
        {
            return text.Trim() == "" ? (object)DBNull.Value : text.Trim();
        }

        object DateValue(string text)
        {
            DateTime date;
            return DateTime.TryParse(text, out date) ? (object)date : DBNull.Value;
        }

        string DateText(object value)
        {
            return value == DBNull.Value
                ? ""
                : ((DateTime)value).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
        }
    }
}
