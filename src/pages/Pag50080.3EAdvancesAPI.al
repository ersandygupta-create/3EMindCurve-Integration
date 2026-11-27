
page 50080 "3E HIS Advances API"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    ApplicationArea = All;
    Caption = 'E3AdvanceAPI';
    DelayedInsert = true;
    EntityName = 'advance';
    EntitySetName = 'advances';
    PageType = API;
    SourceTable = "3E HIS Revenue Staging Table";
    ODataKeyFields = "Entry No.";
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                    Editable = false;
                }
                field(collectionType; Rec."Collection Type")
                {
                    Caption = 'Collection Type';
                }
                field(documentNo; Rec."Document No.")
                {
                    Caption = 'Document No.';
                }
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(amount; Rec.Amount)
                {
                    Caption = 'Amount';
                }
                field(cash; Rec.Cash)
                {
                    Caption = 'Cash';
                }
                field(card; Rec.Card)
                {
                    Caption = 'Card';
                }
                field(cheque; Rec.Cheque)
                {
                    Caption = 'Cheque';
                }
                field(totalAmount; Rec."Total Amount")
                {
                    Caption = 'Total Amount';
                }
                field(hisBillType; Rec."HIS Bill Type")
                {
                    Caption = 'HIS Bill Type';
                }
                field(externalDocumentNo; Rec."External Document No.")
                {
                    Caption = 'External Document No.';
                }
                field(unitCode; Rec."Unit Code")
                {
                    Caption = 'Unit Code';
                }
                field(departmentCode; Rec."Department Code")
                {
                    Caption = 'Department Code';
                }
                field(chequeNo; Rec."Cheque No.")
                {
                    Caption = 'Cheque No.';
                }
                field(chequeDate; Rec."Cheque Date")
                {
                    Caption = 'Cheque Date';
                }
                field(patientName; Rec."Patient Name")
                {
                    Caption = 'Patient Name';
                }
                field(doctor; Rec.Doctor)
                {
                    Caption = 'Doctor';
                }
                field(ipNo; Rec."IP No.")
                {
                    Caption = 'IP No.';
                }
                field(hisUserName; Rec."HIS User Name")
                {
                    Caption = 'HIS User Name';
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        DuplicateCheck();
    end;

    trigger OnModifyRecord(): Boolean
    begin
        DuplicateCheck();
    end;

    local procedure DuplicateCheck()
    var
        RevenueStaging: Record "3E HIS Revenue Staging Table";
    begin
        if Rec."Document No." = '' then
            exit;

        RevenueStaging.SetRange("Collection Type", Rec."Collection Type");
        RevenueStaging.SetRange("Document No.", Rec."Document No.");
        RevenueStaging.SetFilter("Entry No.", '<>%1', Rec."Entry No.");

        if not RevenueStaging.IsEmpty() then
            Error(
                'Duplicate Revenue Entry. Collection Type %1 and Document No. %2 already exist.',
                Rec."Collection Type",
                Rec."Document No.");
    end;
}
