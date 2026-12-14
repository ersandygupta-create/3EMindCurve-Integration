page 50091 "3E HIS Revenue Entries Setup"
{
    ApplicationArea = All;
    Caption = 'Revenue Entries Setup';
    PageType = List;
    SourceTable = "3E HIS Revenue Entries Setup";
    UsageCategory = Administration;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the automatically assigned unique entry number.';
                }

                field("Visit Type"; Rec."Visit Type")
                {
                    ToolTip = 'Specifies the Visit Type for the revenue entries setup.';
                }

                field("Customer Tagging"; Rec."Customer Tagging")
                {
                    ToolTip = 'Specifies the Customer Tagging for the revenue entries setup.';
                }

                field("Type"; Rec."Type")
                {
                    ToolTip = 'Specifies the Type for the revenue entries setup.';
                }

                field("Account Type"; Rec."Account Type")
                {
                    ToolTip = 'Specifies the Account Type for the revenue entries setup.';
                }

                field("Account No."; Rec."Account No.")
                {
                    ToolTip = 'Specifies the Account No. for the revenue entries setup.';
                }

                field("Sign"; Rec."Sign")
                {
                    ToolTip = 'Specifies the Sign for the revenue entries setup.';
                }

                field("Description"; Rec."Description")
                {
                    ToolTip = 'Specifies the Description for the revenue entries setup.';
                }

                field("Check"; Rec."Check")
                {
                    ToolTip = 'Specifies the Check for the revenue entries setup.';
                }
            }
        }
    }
}
