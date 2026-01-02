pageextension 70001 "CDCDocListWithImage" extends "CDC Document List With Image"
{
    layout
    {
        addafter("Custom Search Field Text 2")
        {
            field("Custom Search Field Text 3"; Rec."Custom Search Field Text 3")
            {
                ApplicationArea = All;
                CaptionClass = CustomSearchFieldText3Caption;
                Visible = CustomSearchFieldText3Caption <> '';
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    trigger OnOpenPage()
    var
        myInt: Integer;
    begin
        IF CustomFields.GET('COMPRAS') THEN
            CustomSearchFieldText3Caption := GetCaptionForCustomField('COMPRAS', CustomFields."Text Field 3")
    end;

    procedure GetCaptionForCustomField(DocumentCategory: Code[20]; TemplateFieldCode: Code[20]): Text
    var
        CustomField: Record "CDC Custom Fields";
        TemplateField: Record "CDC Template Field";
    begin
        IF NOT CustomField.GET(DocumentCategory) THEN
            EXIT('');

        IF cOurCDCCustomFields.GetTemplateField(DocumentCategory, TemplateFieldCode, TemplateField) THEN
            EXIT(TemplateField."Field Name");

        EXIT('');
    end;





    var
        CustomSearchFieldText3Caption: Text;
        CustomColumnMgt: Codeunit "CDC Custom Column Mgt.";
        CustomFields: Record "CDC Custom Fields";
        cOurCDCCustomFields: Codeunit "CDCCustomFields_Funtions";
}