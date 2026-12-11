table 50021 "3E HIS Revenue Entries"
{
    Caption = 'HIS Revenue Entries';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
            BlankZero = true;
        }
        field(2; "MRN/INV/Date"; Code[100])
        {
            Caption = 'MRN/INV/Date';
        }
        field(3; "Sl"; Integer)
        {
            Caption = 'Sl';
        }
        field(4; "Visit Type"; Code[20])
        {
            Caption = 'Visit Type';
        }
        field(5; "Branch"; Text[100])
        {
            Caption = 'Branch';
        }
        field(6; "Visit/Admit Date"; Date)
        {
            Caption = 'Visit/Admit Date';
        }
        field(7; "Inv.Closed/Receipt/Refund Date"; Date)
        {
            Caption = 'Inv.Closed/Receipt/Refund Date';
        }
        field(8; "MR No"; Code[50])
        {
            Caption = 'MR No';
        }
        field(9; "Bill Date"; Date)
        {
            Caption = 'Bill Date';
        }
        field(10; "Bill No"; Code[50])
        {
            Caption = 'Bill No';
        }
        field(11; "Ins. Invoice Date"; Date)
        {
            Caption = 'Ins. Invoice Date';
        }
        field(12; "Ins. Invoice No"; Code[50])
        {
            Caption = 'Ins. Invoice No';
        }
        field(13; "Name"; Text[150])
        {
            Caption = 'Name';
        }
        field(14; "Doctor"; Text[150])
        {
            Caption = 'Doctor';
        }
        field(15; "Insurance"; Text[100])
        {
            Caption = 'Insurance';
        }
        field(16; "CPT"; Code[30])
        {
            Caption = 'CPT';
        }
        field(17; "Procedure Group"; Text[100])
        {
            Caption = 'Procedure Group';
        }
        field(18; "Services"; Text[250])
        {
            Caption = 'Services';
        }
        field(19; "Correct Procedure Group"; Text[100])
        {
            Caption = 'Correct Procedure Group';
        }
        field(20; "Check"; Boolean)
        {
            Caption = 'Check';
        }
        field(21; "Gross"; Decimal)
        {
            Caption = 'Gross';
        }
        field(22; "Discount"; Decimal)
        {
            Caption = 'Discount';
        }
        field(23; "Net"; Decimal)
        {
            Caption = 'Net';
        }
        field(24; "Vat Amount"; Decimal)
        {
            Caption = 'Vat Amount';
        }
        field(25; "Total NetInv Amount"; Decimal)
        {
            Caption = 'Total NetInv Amount';
        }
        field(26; "Patient Share"; Decimal)
        {
            Caption = 'Patient Share';
        }
        field(27; "Patient Vat"; Decimal)
        {
            Caption = 'Patient Vat';
        }
        field(28; "Ins. Liability"; Decimal)
        {
            Caption = 'Ins. Liability';
        }
        field(29; "Ins. Vat"; Decimal)
        {
            Caption = 'Ins. Vat';
        }
        field(30; "Net Pat Share"; Decimal)
        {
            Caption = 'Net Pat Share';
        }
        field(31; "Receipt"; Decimal)
        {
            Caption = 'Receipt';
        }
        field(32; "Net Receipt"; Decimal)
        {
            Caption = 'Net Receipt';
        }
        field(33; "Cash Check"; Decimal)
        {
            Caption = 'Cash Check';
        }
        field(34; "Coverage Type"; Text[50])
        {
            Caption = 'Coverage Type';
        }
        field(35; "Corporate Tagging"; Text[100])
        {
            Caption = 'Corporate Tagging';
        }
        field(36; "Department"; Text[100])
        {
            Caption = 'Department';
        }
        field(37; "Customer code"; Code[20])
        {
            Caption = 'Customer code';
        }
        field(38; "GL tagging"; Text[100])
        {
            Caption = 'GL tagging';
        }
        field(39; "Payor Category"; Text[100])
        {
            Caption = 'Payor Category';
        }
        field(40; "Customer name"; Text[100])
        {
            Caption = 'Customer name';
        }
        field(41; IsCreated; Boolean)
        {
            Caption = 'Is Created';
            DataClassification = ToBeClassified;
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
