Function CalcAmount(Price, Hours, StartTime) Export
    Amount = Price * Hours;
    If Hours >= 4 Then
        Amount = Amount * 0.9;          
    EndIf;
    If WeekDay(StartTime) >= 6 Then
        Amount = Amount * 1.2;          
    EndIf;
    Return Round(Amount, 2);
EndFunction


Function PricesOnDate(RoomsArray, Date) Export
    Result = New Map;
    For Each Room In RoomsArray Do
        Result.Insert(Room, Room.PricePerHour);
    EndDo;
    Return Result;
EndFunction