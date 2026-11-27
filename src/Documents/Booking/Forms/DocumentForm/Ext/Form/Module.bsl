&AtClient
Procedure RoomsRoomOnChange(Item)
    RecalcCurrentRow();
EndProcedure

&AtClient
Procedure RoomsStartTimeOnChange(Item)
    RecalcCurrentRow();
EndProcedure

&AtClient
Procedure RoomsHoursOnChange(Item)
    RecalcCurrentRow();
EndProcedure

&AtClient
Procedure RecalcCurrentRow()
    Row = Items.Rooms.CurrentData;
    If Row = Undefined Then
        Return;
    EndIf;
    R = CalcRowAtServer(Row.Room, Row.Hours, Row.StartTime, Object.Date);
    Row.Price  = R.Price;
    Row.Amount = R.Amount;
    Object.Total = Object.Rooms.Total("Amount");
EndProcedure

&AtServerNoContext
Function CalcRowAtServer(Room, Hours, StartTime, DocDate)
    Arr = New Array;
    Arr.Add(Room);
    Price = Pricing.PricesOnDate(Arr, DocDate).Get(Room);
    Price = ?(Price = Undefined, 0, Price);
    Return New Structure("Price, Amount", Price, Pricing.CalcAmount(Price, Hours, StartTime));
EndFunction