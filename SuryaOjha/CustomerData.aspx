
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CustomerData.aspx.cs" Inherits="SuryaOjha.CustomerData" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Customer Data</title>
    <style>
        body {
            font-family: Arial;
            background: #eeeeee;
        }

        .container {
            width: 850px;
            margin: 30px auto;
            background: white;
            padding: 20px;
        }

        .row {
            display: flex;
            gap: 15px;
            margin-bottom: 12px;
        }

        .field {
            flex: 1;
        }

        label {
            display: block;
            margin-bottom: 5px;
        }

        input, select {
            width: 100%;
            padding: 7px;
            box-sizing: border-box;
        }

        .btn {
            padding: 8px 20px;
            margin: 10px 5px;
            cursor: pointer;
        }

        table {
            width: 100%;
            margin-top: 15px;
        }

        td, th {
            padding: 8px;
            border: 1px solid #ccc;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

<div class="container">

    <h2>Customer Data</h2>

    <asp:Label ID="lblMessage" runat="server" ForeColor="Red" />

    <div class="row">
        <div class="field">
            <label>Customer ID</label>
            <asp:TextBox ID="txtCustomerID" runat="server" ReadOnly="true" />
        </div>

        <div class="field">
            <label>First Name</label>
            <asp:TextBox ID="txtFirstName" runat="server" />
        </div>

        <div class="field">
            <label>Last Name</label>
            <asp:TextBox ID="txtLastName" runat="server" />
        </div>
    </div>

    <div class="row">
        <div class="field">
            <label>Date of Birth</label>
            <asp:TextBox ID="txtDOB" runat="server" TextMode="Date" />
        </div>

        <div class="field">
            <label>Gender</label>
            <asp:DropDownList ID="ddlGender" runat="server">
                <asp:ListItem Value="">Select Gender</asp:ListItem>
                <asp:ListItem>Male</asp:ListItem>
                <asp:ListItem>Female</asp:ListItem>
            </asp:DropDownList>
        </div>
    </div>

    <h3>Address Details</h3>

    <div class="row">
        <div class="field">
            <label>Address</label>
            <asp:TextBox ID="txtAddress" runat="server" />
        </div>

        <div class="field">
            <label>City</label>
            <asp:TextBox ID="txtCity" runat="server" />
        </div>

        <div class="field">
            <label>State</label>
            <asp:TextBox ID="txtState" runat="server" />
        </div>
    </div>

    <div class="row">
        <div class="field">
            <label>Pincode</label>
            <asp:TextBox ID="txtPincode" runat="server" />
        </div>

        <div class="field">
            <label>Country</label>
            <asp:TextBox ID="txtCountry" runat="server" Text="India" />
        </div>
    </div>

    <asp:Button ID="btnAdd" runat="server"
        Text="+ Add Address"
        CssClass="btn"
        OnClick="btnAdd_Click" />

    <asp:GridView ID="gvAddress" runat="server"
        AutoGenerateColumns="false"
        OnRowCommand="gvAddress_RowCommand">

        <Columns>
            <asp:BoundField DataField="Address" HeaderText="Address" />
            <asp:BoundField DataField="City" HeaderText="City" />
            <asp:BoundField DataField="State" HeaderText="State" />
            <asp:BoundField DataField="Pincode" HeaderText="Pincode" />
            <asp:BoundField DataField="Country" HeaderText="Country" />

            <asp:ButtonField Text="Remove"
                CommandName="RemoveRow" />
        </Columns>

    </asp:GridView>

    <br />

    <asp:Button ID="btnSave" runat="server"
        Text="Save"
        CssClass="btn"
        OnClick="btnSave_Click" />

    <asp:Button ID="btnReset" runat="server"
        Text="Reset"
        CssClass="btn"
        OnClick="btnReset_Click"
        CausesValidation="false" />

</div>

</form>
</body>
</html>
