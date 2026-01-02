pageextension 70000 "Document Category" extends "CDC Document Category Card"
{
    layout
    {
        addlast(CustomizableColums)
        {
            field(TextField3; CustomFields."Text Field 3")
            {
                ApplicationArea = All;
                CaptionClass = CustomFields.FIELDCAPTION("Text Field 3");
                ToolTip = 'Select a Document Header field to be mapped to this field.';

                trigger OnLookup(var Text: Text): Boolean
                var
                    DataType: Option Text,Number,Date,Boolean,,,,,Lookup;
                begin
                    FindOrInitCategory(CustomFields, Rec.Code);
                    Text := CustomFields.BuildAndShowLookupList(DataType::Text);
                    EXIT(TRUE);
                end;

                trigger OnValidate()
                begin
                    CustomFields.MODIFY(TRUE);
                    cOurCDCCustomFields.UpdateCustomFieldOnModify(Rec, CustomFields."Text Field 3", CustomFields.FieldNo("Text Field 3"));
                end;
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        FindOrInitCategory(CustomFields, Rec.Code);
    end;

    procedure FindOrInitCategory(var CustomFields: Record "CDC Custom Fields"; Category: Code[20]): Boolean
    begin
        IF Category = '' THEN
            EXIT(FALSE);

        IF CustomFields.GET(Category) THEN
            EXIT(TRUE);

        CustomFields.INIT;
        CustomFields.VALIDATE("Document Category", Category);
        EXIT(CustomFields.INSERT);
    end;

    var
        CustomFields: Record "CDC Custom Fields";
        DataType: Option Text,Number,Date,Boolean,,,,,Lookup;
        cOurCDCCustomFields: Codeunit "CDCCustomFields_Funtions";
}