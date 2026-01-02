tableextension 70001 "CDCDocumentExt" extends "CDC Document"
{
    fields
    {
        field(50000; "Custom Search Field Text 3"; Text[50])
        {
            CaptionML = ENU = 'Custom Search Field Text 3', ESP = 'Campo de texto 3';
            //CaptionClass = CustomColumnMgt.GetDocumentFieldCaption(50000);
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        CustomColumnMgt: Codeunit "CDC Custom Column Mgt.";
}