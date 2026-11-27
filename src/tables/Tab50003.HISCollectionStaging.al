
table 50003 "3E HIS Revenue Staging Table"
{
    Caption = 'HIS Revenue Staging Table';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(2; "Collection Type"; Text[50])
        {
            Caption = 'Collection Type';
            DataClassification = CustomerContent;
        }
        field(3; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(4; "Document Date"; Date)
        {
            Caption = 'Document Date';
            DataClassification = CustomerContent;
        }
        field(5; Amount; Decimal)
        {
            Caption = 'Amount';
            DataClassification = CustomerContent;
        }
        field(6; Cash; Decimal)
        {
            Caption = 'Cash';
            DataClassification = CustomerContent;
        }
        field(7; Card; Decimal)
        {
            Caption = 'Card';
            DataClassification = CustomerContent;
        }
        field(8; Cheque; Decimal)
        {
            Caption = 'Cheque';
            DataClassification = CustomerContent;
        }
        field(9; "Total Amount"; Decimal)
        {
            Caption = 'Total Amount';
            DataClassification = CustomerContent;
        }
        field(10; "HIS Bill Type"; Text[3])
        {
            Caption = 'HIS Bill Type';
            DataClassification = CustomerContent;
        }
        field(11; "External Document No."; Code[30])
        {
            Caption = 'External Document No.';
            DataClassification = CustomerContent;
        }
        field(12; "Unit Code"; Code[20])
        {
            Caption = 'Unit Code';
            DataClassification = CustomerContent;
        }
        field(13; "Department Code"; Code[20])
        {
            Caption = 'Department Code';
            DataClassification = CustomerContent;
        }
        field(14; "Cheque No."; Code[30])
        {
            Caption = 'Cheque No.';
            DataClassification = CustomerContent;
        }
        field(15; "Cheque Date"; Date)
        {
            Caption = 'Cheque Date';
            DataClassification = CustomerContent;
        }
        field(16; "Patient Name"; Text[100])
        {
            Caption = 'Patient Name';
            DataClassification = CustomerContent;
        }
        field(17; Doctor; Text[100])
        {
            Caption = 'Doctor';
            DataClassification = CustomerContent;
        }
        field(18; "IP No."; Code[20])
        {
            Caption = 'IP No.';
            DataClassification = CustomerContent;
        }
        field(19; "HIS User Name"; Text[50])
        {
            Caption = 'HIS User Name';
            DataClassification = CustomerContent;
        }
        field(20; "General Entries Created"; Boolean)
        {
            Caption = 'General Entries Created';
            DataClassification = CustomerContent;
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
