codeunit 50006 "3E HIS Revenue Entry Creation"
{
    procedure CreateRevenueEntries(RevenueEntry: Record "3E HIS Revenue Entries")
    var
        IntegrationSetup: Record "3E HIS Integartion Setup";
        IntegrationSetupLine: Record "3E HIS Integration Setup Line";
        RevenueEntryToPost: Record "3E HIS Revenue Entries";
        GenJournalBatch: Record "Gen. Journal Batch";
        GenJournalLine: Record "Gen. Journal Line";
        LineNo: Integer;
        StartingLineNo: Integer;
        Balance: Decimal;
    begin
        RevenueEntry.SetRange(IsCreated, false);
        if not RevenueEntry.FindSet(true) then
            exit;

        IntegrationSetup.Get();
        IntegrationSetupLine.SetRange(Type, IntegrationSetupLine.Type::Revenue);
        if IntegrationSetupLine.Count() <> 1 then
            Error('Configure exactly one Revenue line in HIS Integration Setup.');
        IntegrationSetupLine.FindFirst();
        IntegrationSetupLine.TestField("General Journal Template Code");
        IntegrationSetupLine.TestField("General Journal Batch Code");
        GenJournalBatch.Get(IntegrationSetupLine."General Journal Template Code", IntegrationSetupLine."General Journal Batch Code");

        GenJournalLine.LockTable();
        GenJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
        if GenJournalLine.FindLast() then
            LineNo := GenJournalLine."Line No.";

        repeat
            RevenueEntry.TestField("Visit Type");
            RevenueEntry.TestField("GL tagging");
            RevenueEntry.TestField("Bill No");
            RevenueEntry.TestField("Bill Date");
            StartingLineNo := LineNo;
            Balance := 0;

            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Gross', RevenueEntry.Gross, LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Discount', RevenueEntry.Discount, LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Vat Amount', RevenueEntry."Vat Amount", LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Patient Share', RevenueEntry."Patient Share", LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Patient Vat', RevenueEntry."Patient Vat", LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Ins. Liability', RevenueEntry."Ins. Liability", LineNo, Balance);
            CreateJournalLine(RevenueEntry, IntegrationSetupLine, 'Ins. Vat', RevenueEntry."Ins. Vat", LineNo, Balance);

            if Balance <> 0 then
                Error('Revenue entry %1, bill %2, is out of balance by %3.', RevenueEntry."Entry No.", RevenueEntry."Bill No", Balance);
            if LineNo <> StartingLineNo then begin
                RevenueEntry.IsCreated := true;
                RevenueEntry.Modify();
                if IntegrationSetup."Revenue Creation Enabled" then begin
                    RevenueEntryToPost.SetRange("Entry No.", RevenueEntry."Entry No.");
                    PostRevenueEntries(RevenueEntryToPost);
                end;
            end;
        until RevenueEntry.Next() = 0;
    end;

    local procedure CreateJournalLine(RevenueEntry: Record "3E HIS Revenue Entries"; IntegrationSetupLine: Record "3E HIS Integration Setup Line"; MappingType: Text[50]; Amount: Decimal; var LineNo: Integer; var Balance: Decimal)
    var
        RevenueSetup: Record "3E HIS Revenue Entries Setup";
        GenJournalLine: Record "Gen. Journal Line";
        AccountNo: Code[20];
        PostingDate: Date;
    begin
        if Amount = 0 then
            exit;

        RevenueSetup.SetRange("Visit Type", RevenueEntry."Visit Type");
        RevenueSetup.SetRange("Customer Tagging", RevenueEntry."GL tagging");
        RevenueSetup.SetRange(Type, MappingType);
        if RevenueSetup.Count() <> 1 then
            Error('Configure exactly one Revenue Entries Setup mapping for Visit Type %1, Customer Tagging %2, Type %3.', RevenueEntry."Visit Type", RevenueEntry."GL tagging", MappingType);
        RevenueSetup.FindFirst();

        case UpperCase(DelChr(RevenueSetup.Sign, '<>', ' ')) of
            'DEBIT':
                ;
            'CREDIT':
                Amount := -Amount;
            else
                Error('Sign must be Debit or Credit in Revenue Entries Setup entry %1.', RevenueSetup."Entry No.");
        end;

        if RevenueSetup."Account Type" = RevenueSetup."Account Type"::Customer then begin
            RevenueEntry.TestField("Customer code");
            AccountNo := RevenueEntry."Customer code";
        end else begin
            RevenueSetup.TestField("Account No.");
            AccountNo := RevenueSetup."Account No.";
        end;

        PostingDate := RevenueEntry."Inv.Closed/Receipt/Refund Date";
        if PostingDate = 0D then
            PostingDate := RevenueEntry."Bill Date";

        LineNo += 10000;
        GenJournalLine.Init();
        GenJournalLine.Validate("Journal Template Name", IntegrationSetupLine."General Journal Template Code");
        GenJournalLine.Validate("Journal Batch Name", IntegrationSetupLine."General Journal Batch Code");
        GenJournalLine."Line No." := LineNo;
        if StrLen(RevenueEntry."Bill No") > MaxStrLen(GenJournalLine."Document No.") then
            Error('Bill No. %1 exceeds the general journal document number length.', RevenueEntry."Bill No");
        GenJournalLine.Validate("Document No.", RevenueEntry."Bill No");
        GenJournalLine.Validate("Posting Date", PostingDate);
        GenJournalLine.Validate("Document Date", RevenueEntry."Bill Date");
        GenJournalLine.Validate("Account Type", RevenueSetup."Account Type");
        GenJournalLine.Validate("Account No.", AccountNo);
        GenJournalLine.Validate(Amount, Amount);

        if IntegrationSetupLine."Global Dimension 1 Code" <> '' then
            GenJournalLine.Validate("Shortcut Dimension 1 Code", IntegrationSetupLine."Global Dimension 1 Code");
        if IntegrationSetupLine."Global Dimension 2 Code" <> '' then
            GenJournalLine.Validate("Shortcut Dimension 2 Code", IntegrationSetupLine."Global Dimension 2 Code");

        GenJournalLine."3E HIS Module" := 'Revenue';
        GenJournalLine."3E UHID" := CopyStr(RevenueEntry."MR No", 1, MaxStrLen(GenJournalLine."3E UHID"));
        GenJournalLine."3E Patient Name" := CopyStr(RevenueEntry.Name, 1, MaxStrLen(GenJournalLine."3E Patient Name"));
        GenJournalLine."3E Doctor Name" := CopyStr(RevenueEntry.Doctor, 1, MaxStrLen(GenJournalLine."3E Doctor Name"));
        GenJournalLine."3E Transaction Type" := MappingType;
        GenJournalLine."3E Revenue Entry No." := RevenueEntry."Entry No.";
        GenJournalLine.Insert(true);
        Balance += GenJournalLine.Amount;
    end;

    procedure PostRevenueEntries(RevenueEntry: Record "3E HIS Revenue Entries")
    var
        IntegrationSetupLine: Record "3E HIS Integration Setup Line";
        GenJournalLine: Record "Gen. Journal Line";
        GenJournalBatch: Record "Gen. Journal Batch";
        BalanceJournalLine: Record "Gen. Journal Line";
        PostGenJournalLine: Codeunit "Gen. Jnl.-Post Line";
    begin
        RevenueEntry.SetRange(IsCreated, true);
        if not RevenueEntry.FindSet(true) then
            exit;

        IntegrationSetupLine.SetRange(Type, IntegrationSetupLine.Type::Revenue);
        if IntegrationSetupLine.Count() <> 1 then
            Error('Configure exactly one Revenue line in HIS Integration Setup.');
        IntegrationSetupLine.FindFirst();
        IntegrationSetupLine.TestField("General Journal Template Code");
        IntegrationSetupLine.TestField("General Journal Batch Code");
        GenJournalBatch.Get(IntegrationSetupLine."General Journal Template Code", IntegrationSetupLine."General Journal Batch Code");

        GenJournalLine.LockTable();
        repeat
            GenJournalLine.Reset();
            GenJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
            GenJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
            GenJournalLine.SetRange("3E Revenue Entry No.", RevenueEntry."Entry No.");
            if GenJournalLine.IsEmpty() then
                FilterLegacyJournalLines(GenJournalLine, RevenueEntry);
            if GenJournalLine.FindSet(true) then begin
                BalanceJournalLine.CopyFilters(GenJournalLine);
                BalanceJournalLine.CalcSums(Amount);
                if BalanceJournalLine.Amount <> 0 then
                    Error('Journal lines for revenue entry %1 are out of balance by %2.', RevenueEntry."Entry No.", BalanceJournalLine.Amount);

                repeat
                    GenJournalLine.TestField("Account No.");
                    GenJournalLine.TestField("Bal. Account No.", '');
                    PostGenJournalLine.RunWithCheck(GenJournalLine);
                    GenJournalLine.Delete(true);
                until GenJournalLine.Next() = 0;
            end;
        until RevenueEntry.Next() = 0;
    end;

    local procedure FilterLegacyJournalLines(var GenJournalLine: Record "Gen. Journal Line"; RevenueEntry: Record "3E HIS Revenue Entries")
    var
        OtherRevenueEntry: Record "3E HIS Revenue Entries";
        PostingDate: Date;
    begin
        PostingDate := RevenueEntry."Inv.Closed/Receipt/Refund Date";
        if PostingDate = 0D then
            PostingDate := RevenueEntry."Bill Date";
        GenJournalLine.SetRange("3E Revenue Entry No.", 0);
        GenJournalLine.SetRange("3E HIS Module", 'Revenue');
        GenJournalLine.SetRange("Document No.", RevenueEntry."Bill No");
        GenJournalLine.SetRange("Document Date", RevenueEntry."Bill Date");
        GenJournalLine.SetRange("Posting Date", PostingDate);
        GenJournalLine.SetFilter("3E Transaction Type", 'Gross|Discount|Vat Amount|Patient Share|Patient Vat|Ins. Liability|Ins. Vat');
        if GenJournalLine.IsEmpty() then
            exit;
        OtherRevenueEntry.SetRange("Bill No", RevenueEntry."Bill No");
        OtherRevenueEntry.SetRange("Bill Date", RevenueEntry."Bill Date");
        if OtherRevenueEntry.Count() <> 1 then
            Error('Cannot uniquely identify previously created journal lines for revenue entry %1.', RevenueEntry."Entry No.");
    end;
}
