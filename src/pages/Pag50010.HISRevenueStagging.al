
page 50010 "3E HIS Revenue Stagging"
{
    ApplicationArea = All;
    Caption = 'HIS Revenue Stagging';
    PageType = List;
    Editable = true;
    SourceTable = "3E HIS Revenue Staging Table";
    SourceTableView = Sorting("Entry No.") where("General Entries Created" = filter(false));
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Entry No. field.';
                    Editable = false;
                    Style = StrongAccent;
                    StyleExpr = true;
                }
                field("Collection Type"; Rec."Collection Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the collection type.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document number.';
                }
                field("Document Date"; Rec."Document Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document date.';
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the collection amount.';
                }
                field(Cash; Rec.Cash)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the cash amount.';
                }
                field(Card; Rec.Card)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the card amount.';
                }
                field(Cheque; Rec.Cheque)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the cheque amount.';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total collection amount.';
                }
                field("HIS Bill Type"; Rec."HIS Bill Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HIS bill type.';
                }
                field("External Document No."; Rec."External Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the external document number.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit code.';
                }
                field("Department Code"; Rec."Department Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the department code.';
                }
                field("Cheque No."; Rec."Cheque No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the cheque number.';
                }
                field("Cheque Date"; Rec."Cheque Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the cheque date.';
                }
                field("Patient Name"; Rec."Patient Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the patient name.';
                }
                field(Doctor; Rec.Doctor)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the doctor name.';
                }
                field("IP No."; Rec."IP No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the IP number.';
                }
                field("HIS User Name"; Rec."HIS User Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HIS user name.';
                }
                field("General Entries Created"; Rec."General Entries Created")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether general journal entries have been created.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Create Revenue Entries")
            {
                ApplicationArea = All;
                Image = CreateLedgerBudget;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Creates general journal entries from revenue staging records.';
                Caption = 'Park collection entries';

                trigger OnAction()
                var
                    SelectedCollectionEntries: Record "3E HIS Revenue Staging Table";
                    HISIntegration: Codeunit "3E HIS Integration Mgmt.";
                begin
                    CurrPage.SetSelectionFilter(SelectedCollectionEntries);
                    HISIntegration.InitGenJnlLineRevenueStaging(SelectedCollectionEntries);
                    CurrPage.Update(false);
                end;

            }

            action("Post Revenue Entries")
            {
                ApplicationArea = All;
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Posts the revenue journal entries.';
                Caption = 'Post collection entries';

                trigger OnAction()
                var
                    HISIntegration: Codeunit "3E HIS Integration Mgmt.";
                begin
                    HISIntegration.PostGenJnlLineEntries();
                end;
            }
        }
    }
}
