tableextension 70000 "CDCCustomFields" extends "CDC Custom Fields"
{
    fields
    {
        field(50000; "Text Field 3"; Code[20])
        {
            Caption = 'Text Field 3';
            DataClassification = CustomerContent;
            //The property 'ValidateTableRelation' can only be set if the property 'TableRelation' is set
            //ValidateTableRelation = false;

            trigger OnLookup()
            begin
                Rec.BuildAndShowLookupList(DataType::Text);
            end;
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
    procedure BuildAndShowLookupList(FieldType: Option Text,Number,Date,Boolean,,,,,Lookup): Code[20]
    var
        TemplateField: Record "CDC Template Field";
        Template: Record "CDC Template";
        TempTemplateField: Record "CDC Template Field" temporary;
        CurrentTemplateNo: Code[20];
    begin
        TemplateField.SETRANGE(Type, TemplateField.Type::Header);
        TemplateField.SETRANGE("Data Type", FieldType);
        IF TemplateField.FINDSET THEN
            REPEAT
                IF Template."No." <> TemplateField."Template No." THEN
                    Template.GET(TemplateField."Template No.");
                IF Template."Category Code" = "Document Category" THEN
                    IF Template.Type = Template.Type::Master THEN BEGIN
                        TempTemplateField.SETRANGE(Type, TempTemplateField.Type::Header);
                        TempTemplateField.SETRANGE(Code, TemplateField.Code);
                        IF TempTemplateField.ISEMPTY THEN BEGIN
                            TempTemplateField.RESET;
                            TempTemplateField := TemplateField;
                            TempTemplateField.INSERT;
                        END;
                    END;
            UNTIL TemplateField.NEXT = 0;

        TempTemplateField.RESET;
        IF TempTemplateField.FINDFIRST THEN
            IF PAGE.RUNMODAL(0, TempTemplateField) = ACTION::LookupOK THEN
                EXIT(TempTemplateField.Code);
    end;

    var
        DataType: Option Text,Number,Date,Boolean,,,,,Lookup;
}