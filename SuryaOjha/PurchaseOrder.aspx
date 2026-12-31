<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="PurchaseOrder.aspx.cs" Inherits="SuryaOjha.PurchaseOrder" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Purchase Order Entry</title>
    <script src="Scripts/jquery-3.7.0.min.js"></script>
    <style>
        body {
            font-family: Arial;
            font-size: 13px;
            margin: 15px;
        }

        h2 {
            background: #c8ecd9;
            padding: 8px;
            text-align: center;
        }

        h3 {
            background: #b5d3ee;
            padding: 6px;
        }

        table {
            border-collapse: collapse;
        }

        td, th {
            padding: 4px;
        }

        th {
            background: #dcefc8;
        }

        input, select, textarea {
            padding: 4px;
            border: 1px solid #bbbbbb;
            box-sizing: border-box;
        }

        input[type=number] {
            width: 90px;
        }

        input:required, select:required {
            background: #fdebc0;
        }

        input[readonly], textarea[readonly] {
            background: #eeeeee;
        }

        button, input[type=submit] {
            padding: 6px 14px;
            background: #2f6fab;
            color: white;
            border: none;
            cursor: pointer;
        }
    </style>
</head>
<body>
<form id="form1" runat="server">

    <h2>Purchase Order Entry</h2>

    <asp:Label ID="lblMessage" runat="server" />
    <asp:HiddenField ID="hfPOID" runat="server" Value="0" />

    <table>
        <tr>
            <td>PONO</td>
            <td><asp:TextBox ID="txtPONO" runat="server" ReadOnly="true" /></td>
            <td>Date *</td>
            <td><asp:TextBox ID="txtPODate" runat="server" TextMode="Date" required="required" /></td>
            <td>Valid Till *</td>
            <td><asp:TextBox ID="txtValidTill" runat="server" TextMode="Date" required="required" /></td>
            <td>Branch Name</td>
            <td>
                <asp:DropDownList ID="ddlBranchName" runat="server">
                    <asp:ListItem>ERP</asp:ListItem>
                </asp:DropDownList>
            </td>
        </tr>
        <tr>
            <td>Voucher Name</td>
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
            <td>Est. Date</td>
            <td><asp:TextBox ID="txtEstDate" runat="server" TextMode="Date" /></td>
            <td>Currency</td>
            <td>
                <asp:DropDownList ID="ddlCurrency" runat="server">
                    <asp:ListItem>INR</asp:ListItem>
                    <asp:ListItem>USD</asp:ListItem>
                    <asp:ListItem>EUR</asp:ListItem>
                </asp:DropDownList>
                <asp:TextBox ID="txtExchangeRate" runat="server" Columns="8" required="required" />
            </td>
        </tr>
        <tr>
            <td>Vendor Name *</td>
            <td colspan="3">
                <asp:DropDownList ID="ddlVendor" runat="server" EnableViewState="false" AppendDataBoundItems="true"
                    DataValueField="ID" DataTextField="Name" required="required">
                    <asp:ListItem Value="">Select Vendor</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Del. At *</td>
            <td colspan="3">
                <asp:DropDownList ID="ddlDelivery" runat="server" EnableViewState="false" AppendDataBoundItems="true"
                    DataValueField="ID" DataTextField="Name" required="required">
                    <asp:ListItem Value="">Select Delivery At</asp:ListItem>
                </asp:DropDownList>
            </td>
        </tr>
        <tr>
            <td>Vendor Address</td>
            <td colspan="3"><textarea id="vendorAddress" rows="2" cols="55" readonly></textarea></td>
            <td>Del. Address</td>
            <td colspan="3"><textarea id="deliveryAddress" rows="2" cols="55" readonly></textarea></td>
        </tr>
        <tr>
            <td>GSTIN</td>
            <td colspan="3"><input type="text" id="vendorGst" size="50" readonly></td>
            <td>GSTIN</td>
            <td colspan="3"><input type="text" id="deliveryGst" size="50" readonly></td>
        </tr>
        <tr>
            <td>Payment Term *</td>
            <td colspan="3"><asp:TextBox ID="txtPaymentTerm" runat="server" Columns="50" MaxLength="100" required="required" /></td>
            <td>Ref No</td>
            <td><asp:TextBox ID="txtRefNo" runat="server" MaxLength="30" /></td>
            <td>Ref Date</td>
            <td><asp:TextBox ID="txtRefDate" runat="server" TextMode="Date" /></td>
        </tr>
    </table>

    <h3>Item Detail</h3>

    <table border="1" id="items">
        <thead>
            <tr>
                <th>Seq No</th>
                <th>Item Name</th>
                <th>HSN Code</th>
                <th>Tax Type</th>
                <th>List Rate</th>
                <th>Disc Per (%)</th>
                <th>Disc Amt</th>
                <th>Qty</th>
                <th>UOM</th>
                <th>Rate</th>
                <th>Amount</th>
                <th></th>
            </tr>
            <tr>
                <th colspan="2">Remarks</th>
                <th>Tolerance %</th>
                <th>Requisition No</th>
                <th>Indent No</th>
                <th>Quotation No</th>
                <th colspan="2">JobNo/Name</th>
                <th colspan="2">Grade</th>
                <th>Delivery Date</th>
                <th></th>
            </tr>
        </thead>
    </table>

    <p><button type="button" id="btnAddRow">+</button></p>

    <h3>Business Term</h3>

    <table>
        <tr>
            <td>Total Qty</td>
            <td><input type="text" id="totalQty" readonly></td>
            <td>Total Amount</td>
            <td><input type="text" id="totalAmount" readonly></td>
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
        <tr>
            <td>Department</td>
            <td><asp:TextBox ID="txtDepartment" runat="server" MaxLength="50" /></td>
            <td>Freight Type</td>
            <td>
                <asp:DropDownList ID="ddlFreightType" runat="server">
                    <asp:ListItem Value="">Select</asp:ListItem>
                    <asp:ListItem>Paid</asp:ListItem>
                    <asp:ListItem>To Pay</asp:ListItem>
                </asp:DropDownList>
            </td>
            <td>Remarks</td>
            <td colspan="3"><asp:TextBox ID="txtRemarks" runat="server" Columns="50" MaxLength="500" /></td>
        </tr>
    </table>

    <p>
        <asp:Button ID="btnSave" runat="server" Text="Save" OnClick="btnSave_Click" />
        <asp:Button ID="btnNew" runat="server" Text="New" OnClick="btnNew_Click" formnovalidate="formnovalidate" />
        <button type="button" onclick="window.print()">Print</button>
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
    var deliveryMaster = <%= DeliveryJson %>;
    var savedRows = <%= RowsJson %>;

    function find(list, id) {
        return list.filter(function (x) { return x.ID == id; })[0] || {};
    }

    function loadVendor() {
        var vendor = find(vendorMaster, $('#ddlVendor').val());
        $('#vendorAddress').val(vendor.Address || '');
        $('#vendorGst').val(vendor.GSTNo || '');
    }

    function loadDelivery() {
        var delivery = find(deliveryMaster, $('#ddlDelivery').val());
        $('#deliveryAddress').val(delivery.Address || '');
        $('#deliveryGst').val(delivery.GSTNo || '');
    }

    function loadItem(row) {
        var item = find(itemMaster, row.find('[name=ItemID]').val());
        row.find('.hsn').val(item.HSNCode || '');
        row.find('.tax').val(item.ID ? item.TaxRate.toFixed(2) : '');
        row.find('.uom').val(item.UOM || '');
    }

    function addRow(data) {
        var row = $('<tbody>' +
            '<tr>' +
            '<td class="seq"></td>' +
            '<td><select name="ItemID" required><option value="">Select Item</option></select></td>' +
            '<td><input type="text" class="hsn" size="10" readonly></td>' +
            '<td><input type="text" class="tax" size="10" readonly></td>' +
            '<td><input type="number" name="ListRate" min="0" step="0.01" required></td>' +
            '<td><input type="number" name="DiscPer" min="0" max="100" step="0.01"></td>' +
            '<td><input type="text" class="discAmt" size="10" readonly></td>' +
            '<td><input type="number" name="Qty" min="0.001" step="0.001" required></td>' +
            '<td><input type="text" class="uom" size="6" readonly></td>' +
            '<td><input type="number" class="rate" min="0" step="0.01"></td>' +
            '<td><input type="text" class="amount" size="12" readonly></td>' +
            '<td><button type="button" class="remove">X</button></td>' +
            '</tr>' +
            '<tr>' +
            '<td colspan="2"><input type="text" name="Remarks" size="35" maxlength="200"></td>' +
            '<td><input type="number" name="TolerancePer" min="0" max="100" step="0.01"></td>' +
            '<td><input type="text" name="RequisitionNo" size="10" maxlength="30"></td>' +
            '<td><input type="text" name="IndentNo" size="10" maxlength="30"></td>' +
            '<td><input type="text" name="QuotationNo" size="10" maxlength="30"></td>' +
            '<td colspan="2"><input type="text" name="JobNo" size="25" maxlength="50"></td>' +
            '<td colspan="2"><select name="Grade"><option value="">-Select Grade</option><option>A</option><option>B</option><option>C</option></select></td>' +
            '<td><input type="date" name="DeliveryDate"></td>' +
            '<td></td>' +
            '</tr>' +
            '</tbody>');

        $.each(itemMaster, function (i, item) {
            row.find('[name=ItemID]').append($('<option>').val(item.ID).text(item.Name));
        });

        $.each(data || {}, function (name, value) {
            row.find('[name=' + name + ']').val(value);
        });

        $('#items').append(row);
        loadItem(row);
        setRate(row);
        calculate();
    }

    function setRate(row) {
        var listRate = Math.round(row.find('[name=ListRate]').val() * 100);
        var discPer = Math.round(row.find('[name=DiscPer]').val() * 100);
        var discAmt = Math.round(listRate * discPer / 10000);

        row.find('.discAmt').val((discAmt / 100).toFixed(2));
        row.find('.rate').val(((listRate - discAmt) / 100).toFixed(2));
    }

    function calculate() {
        var totalQty = 0, totalAmount = 0;

        $('#items tbody').each(function (i) {
            var qty = Math.round($(this).find('[name=Qty]').val() * 1000);
            var rate = Math.round($(this).find('.rate').val() * 100);
            var amount = Math.round(qty * rate / 1000);

            $(this).find('.seq').text(i + 1);
            $(this).find('.amount').val((amount / 100).toFixed(2));

            totalQty += qty;
            totalAmount += amount;
        });

        $('#totalQty').val((totalQty / 1000).toFixed(3));
        $('#totalAmount').val((totalAmount / 100).toFixed(2));
    }

    $('#ddlVendor').change(loadVendor);
    $('#ddlDelivery').change(loadDelivery);

    $('#items').on('change', '[name=ItemID]', function () {
        loadItem($(this).closest('tbody'));
    });

    $('#items').on('input', '[name=ListRate], [name=DiscPer]', function () {
        setRate($(this).closest('tbody'));
        calculate();
    });

    $('#items').on('input', '.rate', function () {
        var row = $(this).closest('tbody');
        row.find('[name=ListRate]').val($(this).val());
        row.find('[name=DiscPer]').val('');
        row.find('.discAmt').val('0.00');
        calculate();
    });

    $('#items').on('input', '[name=Qty]', calculate);

    $('#items').on('click', '.remove', function () {
        $(this).closest('tbody').remove();
        calculate();
    });

    $('#btnAddRow').click(function () {
        addRow();
    });

    loadVendor();
    loadDelivery();

    $.each(savedRows, function (i, row) {
        addRow(row);
    });

    if (savedRows.length == 0) {
        addRow();
    }
</script>
</body>
</html>
