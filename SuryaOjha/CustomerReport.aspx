
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CustomerReport.aspx.cs" Inherits="SuryaOjha.CustomerReport" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Customer Report</title>

    <style>
        body {
            font-family: Arial;
            background: #eeeeee;
        }

        .container {
            width: 1000px;
            margin: 30px auto;
            background: white;
            padding: 20px;
        }

        .row {
            display: flex;
            gap: 15px;
            margin-bottom: 15px;
        }

        .field {
            flex: 1;
        }

        label {
            display: block;
            margin-bottom: 5px;
        }

        input {
            width: 100%;
            padding: 8px;
            box-sizing: border-box;
        }

        .btn {
            padding: 9px 22px;
            margin: 10px 5px;
            cursor: pointer;
        }

        table {
            width: 100%;
            margin-top: 20px;
            border-collapse: collapse;
        }

        th, td {
            padding: 9px;
            border: 1px solid #ccc;
        }

        th {
            background: #ddd;
        }
    </style>
</head>

<body>

<form id="form1" runat="server">

<div class="container">

    <h2>Customer Report</h2>

    <h3>Search Criteria</h3>

    <div class="row">

        <div class="field">
            <label>From Date</label>
            <asp:TextBox ID="txtFromDate" runat="server"
                TextMode="Date" />
        </div>

        <div class="field">
            <label>To Date</label>
            <asp:TextBox ID="txtToDate" runat="server"
                TextMode="Date" />
        </div>

        <div class="field">
            <label>Customer ID</label>
            <asp:TextBox ID="txtCustomerID" runat="server" />
        </div>

    </div>

    <div class="row">

        <div class="field">
            <label>State</label>
            <asp:TextBox ID="txtState" runat="server" />
        </div>

        <div class="field">
            <label>City</label>
            <asp:TextBox ID="txtCity" runat="server" />
        </div>

    </div>

    <asp:Button ID="btnSearch" runat="server"
        Text="Search"
        CssClass="btn"
        OnClick="btnSearch_Click" />

    <asp:Button ID="btnReset" runat="server"
        Text="Reset"
        CssClass="btn"
        OnClick="btnReset_Click"
        CausesValidation="false" />

    <br /><br />

    <asp:Label ID="lblMessage" runat="server"
        ForeColor="Green" />

    <h3>Customer Details</h3>

    <asp:GridView ID="gvReport" runat="server"
        AutoGenerateColumns="false"
        EmptyDataText="No customer records found."
        Width="100%">

        <Columns>

            <asp:BoundField DataField="CustomerID"
                HeaderText="Customer ID" />

            <asp:BoundField DataField="FirstName"
                HeaderText="First Name" />

            <asp:BoundField DataField="LastName"
                HeaderText="Last Name" />

            <asp:BoundField DataField="DateOfBirth"
                HeaderText="Date of Birth"
                DataFormatString="{0:dd-MM-yyyy}" />

            <asp:BoundField DataField="Gender"
                HeaderText="Gender" />

            <asp:BoundField DataField="AddressLine"
                HeaderText="Address" />

            <asp:BoundField DataField="City"
                HeaderText="City" />

            <asp:BoundField DataField="State"
                HeaderText="State" />

            <asp:BoundField DataField="Pincode"
                HeaderText="Pincode" />

            <asp:BoundField DataField="Country"
                HeaderText="Country" />

        </Columns>

    </asp:GridView>

    <br />

    <a href="CustomerData.aspx">Back to Customer Data</a>

</div>

</form>

</body>
</html>
