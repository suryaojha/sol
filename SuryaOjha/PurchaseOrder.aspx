<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="PurchaseOrder.aspx.cs" Inherits="SuryaOjha.PurchaseOrder" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Purchase Order</title>
    <script src="Scripts/jquery-3.7.0.min.js"></script>
</head>
<body>
<form id="form1" runat="server">

    <h2>Purchase Order</h2>

    <asp:Label ID="lblMessage" runat="server" />
    <asp:HiddenField ID="hfPOID" runat="server" Value="0" />

    <table>
        <tr>
            <td>PONO *</td>
            <td><asp:TextBox ID="txtPONO" runat="server" MaxLength="30" required="required" /></td>
            <td>Date *</td>
            <td><asp:TextBox ID="txtPODate" runat="server" TextMode="Date" required="required" /></td>
            <td>Valid Till</td>
            <td><asp:TextBox ID="txtValidTill" runat="server" TextMode="Date" /></td>
            <td>Est. Date</td>
            <td><asp:TextBox ID="txtEstDate" runat="server" TextMode="Date" /></td>
        </tr>
        <tr>
            <td>Branch Name</td>
            <td><asp:TextBox ID="txtBranchName" runat="server" MaxLength="100" /></td>
            <td>PO Type</td>
            <td>
                <asp:DropDownList ID="ddlPOType" runat="server">
                    <asp:ListItem>Purchase Order</asp:ListItem>
                    <asp:ListItem>Service Order</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Tax Type</td>
            <td>
                <asp:DropDownList ID="ddlTaxType" runat="server">
                    <asp:ListItem>GST Purchase</asp:ListItem>
                    <asp:ListItem>IGST Purchase</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Currency</td>
            <td>
                <asp:DropDownList ID="ddlCurrency" runat="server">
                    <asp:ListItem>INR</asp:ListItem>
                    <asp:ListItem>USD</asp:ListItem>
                    <asp:ListItem>EUR</asp:ListItem>
                </asp:DropDownList>
            </td>
        </tr>
        <tr>
            <td>Vendor Name *</td>
            <td>
                <asp:DropDownList ID="ddlVendor" runat="server" EnableViewState="false" AppendDataBoundItems="true"
                    DataValueField="VendorID" DataTextField="VendorName" required="required">
                    <asp:ListItem Value="">Select Vendor</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Vendor Address</td>
            <td><input type="text" id="vendorAddress" readonly></td>
            <td>Vendor GST No</td>
            <td><input type="text" id="vendorGst" readonly></td>
        </tr>
        <tr>
            <td>Del. At</td>
            <td><asp:TextBox ID="txtDeliveryAt" runat="server" MaxLength="200" /></td>
            <td>Payment Term</td>
            <td><asp:TextBox ID="txtPaymentTerm" runat="server" MaxLength="100" /></td>
            <td>Department</td>
            <td><asp:TextBox ID="txtDepartment" runat="server" MaxLength="50" /></td>
        </tr>
        <tr>
            <td>Ref No</td>
            <td><asp:TextBox ID="txtRefNo" runat="server" MaxLength="30" /></td>
            <td>Ref Date</td>
            <td><asp:TextBox ID="txtRefDate" runat="server" TextMode="Date" /></td>
            <td>Freight Type</td>
            <td>
                <asp:DropDownList ID="ddlFreightType" runat="server">
                    <asp:ListItem Value="">Select</asp:ListItem>
                    <asp:ListItem>Paid</asp:ListItem>
                    <asp:ListItem>To Pay</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Remarks</td>
            <td><asp:TextBox ID="txtRemarks" runat="server" MaxLength="500" /></td>
        </tr>
        <tr>
            <td>Status</td>
            <td>
                <asp:DropDownList ID="ddlStatus" runat="server">
                    <asp:ListItem>Book</asp:ListItem>
                    <asp:ListItem>Auth</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Entry By *</td>
            <td><asp:TextBox ID="txtEntryBy" runat="server" MaxLength="50" required="required" /></td>
        </tr>
    </table>

    <h3>Item Detail</h3>

    <table border="1">
        <thead>
            <tr>
                <th>Seq No</th>
                <th>Item Name</th>
                <th>HSN Code</th>
                <th>Tax %</th>
                <th>UOM</th>
                <th>Qty</th>
                <th>Rate</th>
                <th>Amount</th>
                <th></th>
            </tr>
        </thead>
        <tbody id="items"></tbody>
        <tfoot>
            <tr>
                <th colspan="5">Total</th>
                <th id="totalQty"></th>
                <th></th>
                <th id="totalAmount"></th>
                <th></th>
            </tr>
        </tfoot>
    </table>

    <p>
        <button type="button" id="btnAddRow">Add Row</button>
        <asp:Button ID="btnSave" runat="server" Text="Save" OnClick="btnSave_Click" />
        <asp:Button ID="btnNew" runat="server" Text="New" OnClick="btnNew_Click" formnovalidate="formnovalidate" />
    </p>

    <h3>Purchase Order List</h3>

    <asp:GridView ID="gvPO" runat="server" AutoGenerateColumns="false" OnRowCommand="gvPO_RowCommand">
        <Columns>
            <asp:BoundField DataField="PONO" HeaderText="PONO" />
            <asp:BoundField DataField="PODate" HeaderText="Date" DataFormatString="{0:dd-MM-yyyy}" />
            <asp:BoundField DataField="VendorName" HeaderText="Vendor Name" />
            <asp:BoundField DataField="TotalQty" HeaderText="Total Qty" DataFormatString="{0:0.###}" />
            <asp:BoundField DataField="TotalAmount" HeaderText="Total Amount" DataFormatString="{0:0.00}" />
            <asp:BoundField DataField="Status" HeaderText="Status" />
            <asp:BoundField DataField="EntryBy" HeaderText="Entry By" />
            <asp:TemplateField>
                <ItemTemplate>
                    <asp:LinkButton runat="server" Text="Edit" CommandName="EditPO"
                        CommandArgument='<%# Eval("POID") %>' />
                    <asp:LinkButton runat="server" Text="Delete" CommandName="DeletePO"
                        CommandArgument='<%# Eval("POID") %>'
                        OnClientClick="return confirm('Delete this Purchase Order?');" />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>

</form>

<script>
    var itemMaster = <%= ItemsJson %>;
    var vendorMaster = <%= VendorsJson %>;
    var savedRows = <%= RowsJson %>;

    function addRow(data) {
        var row = $('<tr>' +
            '<td class="seq"></td>' +
            '<td><select name="itemId" required><option value="">Select Item</option></select></td>' +
            '<td class="hsn"></td>' +
            '<td class="tax"></td>' +
            '<td class="uom"></td>' +
            '<td><input type="number" name="qty" min="0.001" step="0.001" required></td>' +
            '<td><input type="number" name="rate" min="0" step="0.01" required></td>' +
            '<td class="amount"></td>' +
            '<td><button type="button" class="remove">Remove</button></td>' +
            '</tr>');

        $.each(itemMaster, function (i, item) {
            row.find('[name=itemId]').append($('<option>').val(item.ItemID).text(item.ItemName));
        });

        $('#items').append(row);

        if (data) {
            row.find('[name=itemId]').val(data.ItemID);
            row.find('[name=qty]').val(data.Qty);
            row.find('[name=rate]').val(data.Rate);
            loadItem(row);
        }

        calculate();
    }

    function loadItem(row) {
        var id = row.find('[name=itemId]').val();
        var item = itemMaster.filter(function (x) { return x.ItemID == id; })[0];

        row.find('.hsn').text(item ? item.HSNCode : '');
        row.find('.tax').text(item ? item.TaxRate : '');
        row.find('.uom').text(item ? item.UOM : '');
    }

    function loadVendor() {
        var id = $('#ddlVendor').val();
        var vendor = vendorMaster.filter(function (x) { return x.VendorID == id; })[0];

        $('#vendorAddress').val(vendor ? vendor.Address : '');
        $('#vendorGst').val(vendor ? vendor.GSTNo : '');
    }

    function calculate() {
        var totalQty = 0, totalAmount = 0;

        $('#items tr').each(function (i) {
            var qty = Math.round($(this).find('[name=qty]').val() * 1000);
            var rate = Math.round($(this).find('[name=rate]').val() * 100);
            var amount = Math.round(qty * rate / 1000);

            $(this).find('.seq').text(i + 1);
            $(this).find('.amount').text((amount / 100).toFixed(2));

            totalQty += qty;
            totalAmount += amount;
        });

        $('#totalQty').text(totalQty / 1000);
        $('#totalAmount').text((totalAmount / 100).toFixed(2));
    }

    $('#ddlVendor').change(loadVendor);

    $('#items').on('change', '[name=itemId]', function () {
        loadItem($(this).closest('tr'));
    });

    $('#items').on('input', '[name=qty], [name=rate]', calculate);

    $('#items').on('click', '.remove', function () {
        $(this).closest('tr').remove();
        calculate();
    });

    $('#btnAddRow').click(function () {
        addRow();
    });

    loadVendor();

    $.each(savedRows, function (i, row) {
        addRow(row);
    });

    if (savedRows.length == 0) {
        addRow();
    }
</script>
</body>
</html>
