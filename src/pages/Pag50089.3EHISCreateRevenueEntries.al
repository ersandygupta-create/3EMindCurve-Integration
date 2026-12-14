page 50089 "3E HIS Create Revenue Entries"
{
    ApplicationArea = All;
    Caption = 'Create Revenue Entries';
    DelayedInsert = true;
    PageType = List;
    SourceTable = "3E HIS Revenue Entries";
    UsageCategory = Lists;
    SourceTableView = sorting("Entry No.") where(IsCreated = filter(false));

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the automatically assigned unique entry number.';
                }

                field("MRN/INV/Date"; Rec."MRN/INV/Date")
                {
                    ToolTip = 'Specifies the MRN/INV/Date value from the revenue entry.';
                }

                field("Sl"; Rec."Sl")
                {
                    ToolTip = 'Specifies the Sl value from the revenue entry.';
                }

                field("Visit Type"; Rec."Visit Type")
                {
                    ToolTip = 'Specifies the Visit Type value from the revenue entry.';
                }

                field("Branch"; Rec."Branch")
                {
                    ToolTip = 'Specifies the Branch value from the revenue entry.';
                }

                field("Visit/Admit Date"; Rec."Visit/Admit Date")
                {
                    ToolTip = 'Specifies the Visit/Admit Date value from the revenue entry.';
                }

                field("Inv.Closed/Receipt/Refund Date"; Rec."Inv.Closed/Receipt/Refund Date")
                {
                    ToolTip = 'Specifies the Inv.Closed/Receipt/Refund Date value from the revenue entry.';
                }

                field("MR No"; Rec."MR No")
                {
                    ToolTip = 'Specifies the MR No value from the revenue entry.';
                }

                field("Bill Date"; Rec."Bill Date")
                {
                    ToolTip = 'Specifies the Bill Date value from the revenue entry.';
                }

                field("Bill No"; Rec."Bill No")
                {
                    ToolTip = 'Specifies the Bill No value from the revenue entry.';
                }

                field("Ins. Invoice Date"; Rec."Ins. Invoice Date")
                {
                    ToolTip = 'Specifies the Ins. Invoice Date value from the revenue entry.';
                }

                field("Ins. Invoice No"; Rec."Ins. Invoice No")
                {
                    ToolTip = 'Specifies the Ins. Invoice No value from the revenue entry.';
                }

                field("Name"; Rec."Name")
                {
                    ToolTip = 'Specifies the Name value from the revenue entry.';
                }

                field("Doctor"; Rec."Doctor")
                {
                    ToolTip = 'Specifies the Doctor value from the revenue entry.';
                }

                field("Insurance"; Rec."Insurance")
                {
                    ToolTip = 'Specifies the Insurance value from the revenue entry.';
                }

                field("CPT"; Rec."CPT")
                {
                    ToolTip = 'Specifies the CPT value from the revenue entry.';
                }

                field("Procedure Group"; Rec."Procedure Group")
                {
                    ToolTip = 'Specifies the Procedure Group value from the revenue entry.';
                }

                field("Services"; Rec."Services")
                {
                    ToolTip = 'Specifies the Services value from the revenue entry.';
                }

                field("Correct Procedure Group"; Rec."Correct Procedure Group")
                {
                    ToolTip = 'Specifies the Correct Procedure Group value from the revenue entry.';
                }

                field("Check"; Rec."Check")
                {
                    ToolTip = 'Specifies the Check value from the revenue entry.';
                }

                field("Gross"; Rec."Gross")
                {
                    ToolTip = 'Specifies the Gross value from the revenue entry.';
                }

                field("Discount"; Rec."Discount")
                {
                    ToolTip = 'Specifies the Discount value from the revenue entry.';
                }

                field("Net"; Rec."Net")
                {
                    ToolTip = 'Specifies the Net value from the revenue entry.';
                }

                field("Vat Amount"; Rec."Vat Amount")
                {
                    ToolTip = 'Specifies the Vat Amount value from the revenue entry.';
                }

                field("Total NetInv Amount"; Rec."Total NetInv Amount")
                {
                    ToolTip = 'Specifies the Total NetInv Amount value from the revenue entry.';
                }

                field("Patient Share"; Rec."Patient Share")
                {
                    ToolTip = 'Specifies the Patient Share value from the revenue entry.';
                }

                field("Patient Vat"; Rec."Patient Vat")
                {
                    ToolTip = 'Specifies the Patient Vat value from the revenue entry.';
                }

                field("Ins. Liability"; Rec."Ins. Liability")
                {
                    ToolTip = 'Specifies the Ins. Liability value from the revenue entry.';
                }

                field("Ins. Vat"; Rec."Ins. Vat")
                {
                    ToolTip = 'Specifies the Ins. Vat value from the revenue entry.';
                }

                field("Net Pat Share"; Rec."Net Pat Share")
                {
                    ToolTip = 'Specifies the Net Pat Share value from the revenue entry.';
                }

                field("Receipt"; Rec."Receipt")
                {
                    ToolTip = 'Specifies the Receipt value from the revenue entry.';
                }

                field("Net Receipt"; Rec."Net Receipt")
                {
                    ToolTip = 'Specifies the Net Receipt value from the revenue entry.';
                }

                field("Cash Check"; Rec."Cash Check")
                {
                    ToolTip = 'Specifies the Cash Check value from the revenue entry.';
                }

                field("Coverage Type"; Rec."Coverage Type")
                {
                    ToolTip = 'Specifies the Coverage Type value from the revenue entry.';
                }

                field("Corporate Tagging"; Rec."Corporate Tagging")
                {
                    ToolTip = 'Specifies the Corporate Tagging value from the revenue entry.';
                }

                field("Department"; Rec."Department")
                {
                    ToolTip = 'Specifies the Department value from the revenue entry.';
                }

                field("Customer code"; Rec."Customer code")
                {
                    ToolTip = 'Specifies the Customer code value from the revenue entry.';
                }

                field("GL tagging"; Rec."GL tagging")
                {
                    ToolTip = 'Specifies the GL tagging value from the revenue entry.';
                }

                field("Payor Category"; Rec."Payor Category")
                {
                    ToolTip = 'Specifies the Payor Category value from the revenue entry.';
                }

                field("Customer name"; Rec."Customer name")
                {
                    ToolTip = 'Specifies the Customer name value from the revenue entry.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(CreateRevenueEntries)
            {
                Caption = 'Create Revenue Entries';
                Image = CreateLedgerBudget;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Creates general journal lines for the selected revenue entries.';

                trigger OnAction()
                var
                    SelectedEntries: Record "3E HIS Revenue Entries";
                    RevenueIntegration: Codeunit "3E HIS Revenue Entry Creation";
                begin
                    CurrPage.SaveRecord();
                    CurrPage.SetSelectionFilter(SelectedEntries);
                    RevenueIntegration.CreateRevenueEntries(SelectedEntries);
                    CurrPage.Update(false);
                end;
            }
            action(PostRevenueEntries)
            {
                Caption = 'Post Revenue Entries';
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Posts the general journal lines for the selected revenue entries.';

                trigger OnAction()
                var
                    SelectedEntries: Record "3E HIS Revenue Entries";
                    RevenueIntegration: Codeunit "3E HIS Revenue Entry Creation";
                begin
                    CurrPage.SaveRecord();
                    CurrPage.SetSelectionFilter(SelectedEntries);
                    if not Confirm('Do you want to post the selected revenue entries?', false) then
                        exit;
                    RevenueIntegration.PostRevenueEntries(SelectedEntries);
                    CurrPage.Update(false);
                end;
            }

        }
    }
}