codeunit 50005 "3E HIS GRN Excel Upload"
{
    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        ColumnNames: List of [Text];
        RowNo: Integer;
        ColumnsLbl: Label 'Record Type|Document Type|Document No.|Type|Vendor Name|Vendor Invoice No.|Vendor Invoice Date|Unit Code|Department Code|Purchase Order No.|Purchase Order Date|Posting Date|Store Name|Line No.|Purchase Account|Item No.|Item Name|Item Category Code|Item Category Name|Item Sub Category|Batch No|Expiry Date|Unit Cost|Received Qty|Free Qty|Gross Amount|Discount %|Discount|Other Charges|Amount|VAT Per|VAT Amount', Locked = true;
        InvalidValueErr: Label 'Excel row %1, column %2 must contain %3.';

    [CommitBehavior(CommitBehavior::Error)]
    procedure Upload()
    var
        GRNHeader: Record "3E HIS Purchase Header";
        ExcelRow: Record "Excel Buffer" temporary;
        ImportedDocuments: List of [Code[20]];
        Workbook: InStream;
        SheetName: Text;
        OpenError: Text;
        LineCount: Integer;
    begin
        if not UploadIntoStream('Excel Workbook (*.xlsx)|*.xlsx', Workbook) then
            exit;

        Clear(ExcelBuffer);
        ExcelBuffer.DeleteAll();
        SheetName := ExcelBuffer.SelectSheetsNameStream(Workbook);
        if SheetName = '' then
            exit;

        Workbook.ResetPosition();
        OpenError := ExcelBuffer.OpenBookStream(Workbook, SheetName);
        if OpenError <> '' then
            Error('%1', OpenError);

        ExcelBuffer.ReadSheet();
        ExcelBuffer.CloseBook();
        ColumnNames := ColumnsLbl.Split('|');
        CheckColumns();

        GRNHeader.LockTable();
        ExcelRow.Copy(ExcelBuffer, true);
        ExcelRow.SetFilter("Row No.", '>1');
        RowNo := 1;
        if ExcelRow.FindSet() then
            repeat
                if (ExcelRow."Row No." <> RowNo) and (ExcelRow."Cell Value as Text".Trim() <> '') then begin
                    RowNo := ExcelRow."Row No.";
                    ImportRow(ImportedDocuments);
                    LineCount += 1;
                end;
            until ExcelRow.Next() = 0;

        if LineCount = 0 then
            Error('The worksheet contains no GRN lines.');

        Message('Uploaded %1 GRN(s) and %2 line(s).', ImportedDocuments.Count(), LineCount);
    end;

    local procedure CheckColumns()
    var
        ColumnNo: Integer;
    begin
        RowNo := 1;
        for ColumnNo := 1 to ColumnNames.Count() do
            if LowerCase(CellText(ColumnNo)) <> LowerCase(ColumnNames.Get(ColumnNo)) then
                Error('Excel row 1, column %1 must be headed %2.', ColumnNo, ColumnNames.Get(ColumnNo));
    end;

    local procedure ImportRow(var ImportedDocuments: List of [Code[20]])
    var
        Header: Record "3E HIS Purchase Header";
        RowHeader: Record "3E HIS Purchase Header";
        Line: Record "3E HIS Purchase Line";
        ExistingLine: Record "3E HIS Purchase Line";
        LineNo: Integer;
        ExpiryDate: Date;
    begin
        ReadHeader(RowHeader);

        Header.SetRange("Record Type", RowHeader."Record Type");
        Header.SetRange("Document Type", RowHeader."Document Type");
        Header.SetRange("Document No.", RowHeader."Document No.");
        if Header.FindFirst() then begin
            if not ImportedDocuments.Contains(RowHeader."Document No.") then
                Error('Excel row %1: GRN %2 already exists.', RowNo, RowHeader."Document No.");
            CheckHeader(Header, RowHeader);
        end else begin
            Header := RowHeader;
            ResolveVendor(Header);
            Header.Insert(true);
            ImportedDocuments.Add(Header."Document No.");
        end;

        if not Evaluate(LineNo, CellText(14)) or (LineNo <= 0) then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(14), 'a positive integer');

        ExistingLine.SetRange("Record Type", RowHeader."Record Type");
        ExistingLine.SetRange("Document Type", RowHeader."Document Type");
        ExistingLine.SetRange("Document No.", RowHeader."Document No.");
        ExistingLine.SetRange("Line No.", LineNo);
        if not ExistingLine.IsEmpty() then
            Error('Excel row %1 repeats line %2 for GRN %3.', RowNo, LineNo, Header."Document No.");

        Line.Init();
        Line."Record Type" := Line."Record Type"::GRN;
        Line."Document Type" := Line."Document Type"::Order;
        Line."Document No." := Header."Document No.";
        Line."Line No." := LineNo;
        Line."Shortcut Dimension 1 Code" := Header."Shortcut Dimension 1 Code";
        Line."Shortcut Dimension 2 Code" := Header."Shortcut Dimension 2 Code";
        Line."Item Type" := Line."Item Type"::Item;
        Line."Purchase Account" := ReadText(15, MaxStrLen(Line."Purchase Account"));
        Line."Item No." := ReadText(16, MaxStrLen(Line."Item No."));
        Line."Item Name" := ReadText(17, MaxStrLen(Line."Item Name"));
        Line."Item Category Code" := ReadText(18, MaxStrLen(Line."Item Category Code"));
        Line."Item Category Name" := ReadText(19, MaxStrLen(Line."Item Category Name"));
        Line."Item Sub Category" := ReadText(20, MaxStrLen(Line."Item Sub Category"));
        Line."Batch No" := ReadText(21, MaxStrLen(Line."Batch No"));
        Line."Unit Cost" := ReadDecimal(23);
        Line."Received Qty" := ReadDecimal(24);
        Line."Free Qty" := ReadDecimal(25);
        Line."Gross Amount" := ReadDecimal(26);
        Line."Discount %" := ReadDecimal(27);
        Line.Discount := ReadDecimal(28);
        Line."Other Charges" := ReadDecimal(29);
        Line.Amount := ReadDecimal(30);
        Line."VAT Amount" := ReadDecimal(32);
        Line."VAT Per" := ReadText(31, MaxStrLen(Line."VAT Per"));
        if Line."VAT Per" <> '' then
            ReadDecimal(31);

        ExpiryDate := ReadDate(22);
        if ExpiryDate <> 0D then
            Line."Expiry Date" := CreateDateTime(ExpiryDate, 000000T);

        Line.Insert(true);
        Header."No. of Lines" += 1;
        Header.Amount += Line.Amount;
        Header.Modify(true);
    end;

    local procedure ReadHeader(var Header: Record "3E HIS Purchase Header")
    begin
        Header.Init();
        if UpperCase(CellText(1)) <> 'GRN' then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(1), 'GRN');

        if UpperCase(CellText(2)) <> 'ORDER' then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(2), 'Order');

        if UpperCase(CellText(4)) <> 'VENDOR' then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(4), 'Vendor');

        Header."Record Type" := Header."Record Type"::GRN;
        Header."Document Type" := Header."Document Type"::Order;
        Header.Type := Header.Type::Vendor;
        Header."Document No." := ReadText(3, MaxStrLen(Header."Document No."));
        if Header."Document No." = '' then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(3), 'a GRN document number');

        Header."Vendor Name" := ReadText(5, MaxStrLen(Header."Vendor Name"));
        Header."Vendor Invoice No." := ReadText(6, MaxStrLen(Header."Vendor Invoice No."));
        Header."Vendor Invoice Date" := ReadDate(7);
        Header."Shortcut Dimension 1 Code" := ReadText(8, MaxStrLen(Header."Shortcut Dimension 1 Code"));
        Header."Shortcut Dimension 2 Code" := ReadText(9, MaxStrLen(Header."Shortcut Dimension 2 Code"));
        Header."Purchase Order No." := ReadText(10, MaxStrLen(Header."Purchase Order No."));
        Header."Purchase Order Date" := ReadDate(11);
        Header."Posting Date" := ReadDate(12);
        Header."Store Name" := ReadText(13, MaxStrLen(Header."Store Name"));
        if Header."Posting Date" = 0D then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(12), 'a posting date');

        Header."Document Date" := Header."Posting Date";
    end;

    local procedure ResolveVendor(var Header: Record "3E HIS Purchase Header")
    var
        Vendor: Record Vendor;
    begin
        if Header."Vendor Name" = '' then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(5), 'a vendor name');

        Vendor.SetRange(Name, Header."Vendor Name");
        if not Vendor.FindSet() then
            Error('Excel row %1: Vendor %2 was not found.', RowNo, Header."Vendor Name");

        Header."Vendor No." := Vendor."No.";
        if Vendor.Next() <> 0 then
            Error('Excel row %1: More than one vendor is named %2.', RowNo, Header."Vendor Name");
    end;

    local procedure CheckHeader(Header: Record "3E HIS Purchase Header"; RowHeader: Record "3E HIS Purchase Header")
    begin
        if (Header."Vendor Name" <> RowHeader."Vendor Name") or
           (Header."Vendor Invoice No." <> RowHeader."Vendor Invoice No.") or
           (Header."Vendor Invoice Date" <> RowHeader."Vendor Invoice Date") or
           (Header."Shortcut Dimension 1 Code" <> RowHeader."Shortcut Dimension 1 Code") or
           (Header."Shortcut Dimension 2 Code" <> RowHeader."Shortcut Dimension 2 Code") or
           (Header."Purchase Order No." <> RowHeader."Purchase Order No.") or
           (Header."Purchase Order Date" <> RowHeader."Purchase Order Date") or
           (Header."Posting Date" <> RowHeader."Posting Date") or
           (Header."Store Name" <> RowHeader."Store Name") then
            Error('Excel row %1 has different header values for GRN %2. Repeat the same header values on each line.', RowNo, RowHeader."Document No.");
    end;

    local procedure CellText(ColumnNo: Integer): Text
    begin
        if ExcelBuffer.Get(RowNo, ColumnNo) then
            exit(ExcelBuffer."Cell Value as Text".Trim());
        exit('');
    end;

    local procedure ReadText(ColumnNo: Integer; MaxLength: Integer): Text
    var
        Value: Text;
    begin
        Value := CellText(ColumnNo);
        if StrLen(Value) > MaxLength then
            Error('Excel row %1, column %2 exceeds the maximum of %3 characters.', RowNo, ColumnNames.Get(ColumnNo), MaxLength);

        exit(Value);
    end;

    local procedure ReadDate(ColumnNo: Integer): Date
    var
        Value: Text;
        ParsedDate: Date;
    begin
        Value := CellText(ColumnNo);
        if Value = '' then
            exit(0D);

        if (ExcelBuffer."Cell Type" = ExcelBuffer."Cell Type"::Date) and Evaluate(ParsedDate, Value) then
            exit(ParsedDate);

        // Read DD-MM-YYYY independently of the Business Central regional settings.
        if (StrLen(Value) = 10) and (CopyStr(Value, 3, 1) = '-') and (CopyStr(Value, 6, 1) = '-') then
            Value := CopyStr(Value, 7, 4) + '-' + CopyStr(Value, 4, 2) + '-' + CopyStr(Value, 1, 2);

        if Evaluate(ParsedDate, Value, 9) then
            exit(ParsedDate);

        Error(InvalidValueErr, RowNo, ColumnNames.Get(ColumnNo), 'an Excel date or a date in DD-MM-YYYY format');
    end;

    local procedure ReadDecimal(ColumnNo: Integer): Decimal
    var
        Value: Text;
        ParsedDecimal: Decimal;
    begin
        Value := CellText(ColumnNo);
        if Value = '' then
            exit(0);

        if (ExcelBuffer."Cell Type" = ExcelBuffer."Cell Type"::Number) and Evaluate(ParsedDecimal, Value) then
            exit(ParsedDecimal);

        if not Evaluate(ParsedDecimal, DelChr(Value, '=', ','), 9) then
            Error(InvalidValueErr, RowNo, ColumnNames.Get(ColumnNo), 'a number with a period as the decimal separator');

        exit(ParsedDecimal);
    end;
}
