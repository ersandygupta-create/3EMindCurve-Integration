table 50022 "3E HIS Revenue Entries Setup"
{
    Caption = 'Revenue Entries Setup';
    DataClassification = CustomerContent;
    LookupPageId = "3E HIS Revenue Entries Setup";
    DrillDownPageId = "3E HIS Revenue Entries Setup";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            BlankZero = true;
            Editable = false;
        }
        field(2; "Visit Type"; Text[5])
        {
            Caption = 'Visit Type';
        }
        field(3; "Customer Tagging"; Text[60])
        {
            Caption = 'Customer Tagging';
        }
        field(4; "Type"; Text[50])
        {
            Caption = 'Type';
        }
        field(5; "Account Type"; Enum "Gen. Journal Account Type")
        {
            Caption = 'Account Type';
            trigger OnValidate()
            begin
                if "Account Type" <> xRec."Account Type" then
                    Clear("Account No.");
            end;
        }
        field(6; "Account No."; Code[20])
        {
            Caption = 'Account No.';
            TableRelation = if ("Account Type" = const("G/L Account")) "G/L Account" where("Account Type" = const(Posting), Blocked = const(false))
            else if ("Account Type" = const(Customer)) Customer
            else if ("Account Type" = const(Vendor)) Vendor
            else if ("Account Type" = const("Bank Account")) "Bank Account"
            else if ("Account Type" = const("Fixed Asset")) "Fixed Asset"
            else if ("Account Type" = const("IC Partner")) "IC Partner"
            else if ("Account Type" = const(Employee)) Employee;

            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
                Customer: Record Customer;
                Vendor: Record Vendor;
                BankAccount: Record "Bank Account";
                FixedAsset: Record "Fixed Asset";
                ICPartner: Record "IC Partner";
                Employee: Record Employee;
            begin
                Clear(Description);
                if "Account No." = '' then
                    exit;

                case "Account Type" of
                    "Account Type"::"G/L Account":
                        if GLAccount.Get("Account No.") then
                            Description := GLAccount.Name;
                    "Account Type"::Customer:
                        if Customer.Get("Account No.") then
                            Description := Customer.Name;
                    "Account Type"::Vendor:
                        if Vendor.Get("Account No.") then
                            Description := Vendor.Name;
                    "Account Type"::"Bank Account":
                        if BankAccount.Get("Account No.") then
                            Description := BankAccount.Name;
                    "Account Type"::"Fixed Asset":
                        if FixedAsset.Get("Account No.") then
                            Description := FixedAsset.Description;
                    "Account Type"::"IC Partner":
                        if ICPartner.Get("Account No.") then
                            Description := ICPartner.Name;
                    "Account Type"::Employee:
                        if Employee.Get("Account No.") then
                            Description := CopyStr(Employee.FullName(), 1, MaxStrLen(Description));
                end;
            end;
        }
        field(7; "Sign"; Text[30])
        {
            Caption = 'Sign';
        }
        field(8; "Description"; Text[100])
        {
            Caption = 'Description';
        }
        field(9; "Check"; Boolean)
        {
            Caption = 'Check';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
