Procedure Posting(Cancel, PostingMode)
    RegisterRecords.Revenue.Write = True;
    For Each Row In Rooms Do
        Rec = RegisterRecords.Revenue.Add();
        Rec.Period   = Date;
        Rec.Room     = Row.Room;
        Rec.Customer = Customer;
        Rec.Hours    = Row.Hours;
        Rec.Amount   = Row.Amount;
    EndDo;
EndProcedure