codeunit 70000 "CDCCustomFields_Funtions"
{
    trigger OnRun()
    begin

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CDC Capture Management", OnAfterUpdateFieldValue, '', false, false)]
    local procedure es_OnAfterUpdateFieldValue(DocumentNo: Code[20]; PageNo: Integer; LineNo: Integer; var "Field": Record "CDC Template Field"; Word: Text[1024]; Manual: Boolean; UpdatedByUser: Boolean)
    var
        rlCDCDocument: Record "CDC Document";
        vlFieldInteger: Integer;
    begin
        IF NOT rlCDCDocument.GET(DocumentNo) THEN
            EXIT;
        vlFieldInteger := GetCustomColumnForFieldCode(rlCDCDocument, "Field"."Code");
        Case true of
            rlCDCDocument.FieldNo("Custom Search Field Text 3") = vlFieldInteger:
                begin
                    UpdateCustomField(rlCDCDocument, "Field"."Code", vlFieldInteger);
                end;

        End;
    end;

    [EventSubscriber(ObjectType::Table, Database::"CDC Custom Fields", OnBeforeModifyEvent, '', false, false)]
    local procedure es_CDCCustomFields(var Rec: Record "CDC Custom Fields"; var xRec: Record "CDC Custom Fields"; RunTrigger: Boolean)
    var
        rlCDCDocument: Record "CDC Document";
    begin
        //If (Rec."Text Field 3" <> xRec."Text Field 3") AND (Rec."Text Field 3" = '') then begin
        IF Rec."Text Field 3" = '' then begin
            rlCDCDocument.SetRange("Document Category Code", Rec."Document Category");
            rlCDCDocument.ModifyAll("Custom Search Field Text 3", '');
        end;
    end;

    local procedure GetCustomColumnForFieldCode(Document: Record "CDC Document"; FieldCode: Code[20]): Integer
    var
        CustomFields: Record "CDC Custom Fields";
    begin

        //Add more fields here if is needed
        IF FieldCode = '' THEN
            EXIT(0);

        IF NOT CustomFields.GET(Document."Document Category Code") THEN
            EXIT(0);

        CASE FieldCode OF
            CustomFields."Text Field 3":
                EXIT(Text3FieldNo);
        END;

        EXIT(0);
    end;

    procedure Text3FieldNo(): Integer
    begin
        //Add more fields here if is needed
        EXIT(50000);
    end;

    procedure UpdateCustomFieldOnModify(var Document: Record "CDC Document Category"; TemplateFieldCode: Code[20]; Column: Integer)
    var
        CustomFields: Record "CDC Custom Fields";
        CaptureMgt: Codeunit "CDC Capture Management";
        FldRef: FieldRef;
        RecRef: RecordRef;
        FieldType: Option Header,Line;
        rlCDCDocument: Record "CDC Document";
    begin
        Clear(rlCDCDocument);
        rlCDCDocument.SetRange("Document Category Code", Document.Code);
        rlCDCDocument.SetFilter("Template No.", '<>%1', '');
        If rlCDCDocument.FindSet() then
            repeat
                UpdateCustomField(rlCDCDocument, TemplateFieldCode, Column);
            until rlCDCDocument.Next() = 0;
    end;

    procedure UpdateCustomField(var Document: Record "CDC Document"; TemplateFieldCode: Code[20]; Column: Integer)
    var
        CustomFields: Record "CDC Custom Fields";
        CaptureMgt: Codeunit "CDC Capture Management";
        FldRef: FieldRef;
        RecRef: RecordRef;
        FieldType: Option Header,Line;
    begin
        CASE GetTemplateFieldType(Document."Document Category Code", TemplateFieldCode) OF
            DataType::Text:
                BEGIN
                    RecRef.GETTABLE(Document);
                    FldRef := RecRef.FIELD(Column);
                    FldRef.VALUE := COPYSTR(CaptureMgt.GetText(Document, FieldType::Header, TemplateFieldCode, 0), 1, FldRef.LENGTH);
                    RecRef.MODIFY;
                    RecRef.SETTABLE(Document);
                    RecRef.CLOSE;
                END;
        end;

    end;

    procedure GetTemplateFieldType(DocumentCategory: Code[20]; FieldCode: Code[20]): Integer
    var
        TemplateField: Record "CDC Template Field";
    begin
        IF GetTemplateField(DocumentCategory, FieldCode, TemplateField) THEN
            EXIT(TemplateField."Data Type")
        ELSE
            EXIT(99);
    end;

    procedure GetTemplateField(DocumentCategory: Code[20]; FieldCode: Code[20]; var TemplateField: Record "CDC Template Field"): Boolean
    begin
        TemplateField.SETRANGE(Code, FieldCode);
        TemplateField.SETRANGE(Type, TemplateField.Type::Header);
        IF TemplateField.FINDSET THEN
            REPEAT
                IF IsCorrectDocumentCategory(TemplateField."Template No.", DocumentCategory) THEN
                    EXIT(TRUE);
            UNTIL TemplateField.NEXT = 0;

        EXIT(FALSE);
    end;

    procedure IsCorrectDocumentCategory(TemplateNo: Code[20]; DocumentCategory: Code[20]): Boolean
    var
        Template: Record "CDC Template";
    begin
        IF NOT Template.GET(TemplateNo) THEN
            EXIT(FALSE);

        EXIT(Template."Category Code" = DocumentCategory);
    end;



    var
        DataType: Option Text,Number,Date,Boolean,,,,,Lookup;
        CustomFields: Record "CDC Custom Fields";
}