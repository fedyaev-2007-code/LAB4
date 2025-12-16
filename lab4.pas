program lab4;

uses
  Crt;

type
  PNode = ^TNode;
  TNode = record
    data: string;
    next: PNode;
  end;

  TMenu = (mAdd, mRemove, mShow, mFind, mClear, mExit);

var
  head: PNode = nil;
  menuPos: TMenu = mAdd;

function CreateNode(v: string): PNode;
var
  n: PNode;
begin
  New(n);
  n^.data := v;
  n^.next := nil;
  CreateNode := n;
end;

function GetLast: PNode;
var
  n: PNode;
begin
  if head = nil then GetLast := nil
  else begin
    n := head;
    while n^.next <> head do n := n^.next;
    GetLast := n;
  end;
end;

function CountListElements: Integer;
var
  current: PNode;
  count: Integer;
begin
  if head = nil then
    CountListElements := 0
  else begin
    count := 0;
    current := head;
    repeat
      count := count + 1;
      current := current^.next;
    until current = head;
    CountListElements := count;
  end;
end;

function ValueExists(v: string): boolean;
var
  n: PNode;
begin
  if head = nil then ValueExists := false
  else begin
    n := head;
    repeat
      if n^.data = v then begin 
        ValueExists := true; 
        Exit; 
      end;
      n := n^.next;
    until n = head;
    ValueExists := false;
  end;
end;

function IsValidNumber(s: string): boolean;
var
  i: Integer;
  hasDot: Boolean;
  digitCount: Integer;
begin
  if Length(s) = 0 then begin
    IsValidNumber := false;
    Exit;
  end;
  
  for i := 1 to Length(s) do
    if s[i] = ',' then s[i] := '.';
  
  hasDot := false;
  digitCount := 0;
  
  for i := 1 to Length(s) do begin
    if (s[i] >= '0') and (s[i] <= '9') then begin
      digitCount := digitCount + 1;
    end
    else if s[i] = '.' then begin
      if hasDot then begin
        IsValidNumber := false;
        Exit;
      end;
      hasDot := true;
      if (i = 1) or (i = Length(s)) then begin
        IsValidNumber := false;
        Exit;
      end;
    end
    else if (s[i] = '-') and (i = 1) then begin
      if Length(s) = 1 then begin
        IsValidNumber := false;
        Exit;
      end;
    end
    else begin
      IsValidNumber := false;
      Exit;
    end;
  end;
  
  if digitCount = 0 then
    IsValidNumber := false
  else
    IsValidNumber := true;
end;

function ReadNumberString(prompt: string): string;
var
  s: string;
  i: Integer;
begin
  repeat
    write(prompt);
    readln(s);
    
    if Length(s) = 0 then begin
      writeln('Ошибка! Введите число.');
      Continue;
    end;
    
    for i := 1 to Length(s) do
      if s[i] = ',' then s[i] := '.';
    
    if not IsValidNumber(s) then begin
      writeln('Ошибка! Введите корректное число.');
      Continue;
    end;
    
    if Pos('.', s) > 0 then begin
      while (Length(s) > 0) and (s[Length(s)] = '0') do
        Delete(s, Length(s), 1);
      if (Length(s) > 0) and (s[Length(s)] = '.') then
        Delete(s, Length(s), 1);
    end;
    
    Break;
  until false;
  
  ReadNumberString := s;
end;

procedure ShowMenu;
var
  count: Integer;
begin
  ClrScr;
  writeln('=== ЦИКЛИЧЕСКИЙ ОДНОСВЯЗНЫЙ СПИСОК ===');
  writeln;
  
  count := CountListElements;
  if count = 0 then 
    writeln('Состояние: список пуст')
  else
    writeln('Состояние: элементов - ', count, ' (циклический)');
    
  writeln;
  
  if menuPos = mAdd then write('-> ') else write('   ');
  writeln('1. Добавить элемент');
  
  if menuPos = mRemove then write('-> ') else write('   ');
  writeln('2. Удалить элемент');
  
  if menuPos = mShow then write('-> ') else write('   ');
  writeln('3. Показать список');
  
  if menuPos = mFind then write('-> ') else write('   ');
  writeln('4. Найти элемент');
  
  if menuPos = mClear then write('-> ') else write('   ');
  writeln('5. Очистить список');
  
  if menuPos = mExit then write('-> ') else write('   ');
  writeln('6. Выход');
  
  writeln;
  writeln('Управление: W/S (Ц/Ы) - навигация, Enter - выбор');
end;

procedure HandleNavigation(key: char);
var
  ch: char;
begin
  ch := UpCase(key);
  if (ch = 'W') or (ch = #246) or (ch = 'Ц') then
    case menuPos of
      mRemove: menuPos := mAdd;
      mShow:   menuPos := mRemove;
      mFind:   menuPos := mShow;
      mClear:  menuPos := mFind;
      mExit:   menuPos := mClear;
      mAdd:    menuPos := mExit;
    end
  else if (ch = 'S') or (ch = #235) or (ch = 'Ы') then
    case menuPos of
      mAdd:    menuPos := mRemove;
      mRemove: menuPos := mShow;
      mShow:   menuPos := mFind;
      mFind:   menuPos := mClear;
      mClear:  menuPos := mExit;
      mExit:   menuPos := mAdd;
    end;
end;

procedure AddElement;
var
  value: string;
  newNode, lastNode: PNode;
begin
  ClrScr;
  writeln('=== ДОБАВЛЕНИЕ ЭЛЕМЕНТА ===');
  
  value := ReadNumberString('Введите число: ');
  
  if ValueExists(value) then begin
    writeln('Ошибка: число ', value, ' уже существует в списке!');
    write('Нажмите Enter...'); readln;
    Exit;
  end;
  
  newNode := CreateNode(value);
  
  if head = nil then begin
    head := newNode;
    head^.next := head;
    writeln('Создан первый элемент списка: ', value);
  end
  else begin
    lastNode := GetLast;
    lastNode^.next := newNode;
    newNode^.next := head;
    writeln('Элемент ', value, ' добавлен в конец списка');
  end;
  
  write('Нажмите Enter...'); readln;
end;

procedure RemoveElement;
var
  value: string;
  current, previous, lastNode: PNode;
begin
  ClrScr;
  writeln('=== УДАЛЕНИЕ ЭЛЕМЕНТА ===');
  writeln;
  
  if head = nil then begin
    writeln('Список пуст!'); 
    write('Нажмите Enter...'); readln;
    Exit;
  end;
  
  value := ReadNumberString('Введите число для удаления: ');
  
  if (head^.next = head) and (head^.data = value) then begin
    Dispose(head);
    head := nil;
    writeln('Удален последний элемент ', value, '. Список пуст.');
    write('Нажмите Enter...'); readln;
    Exit;
  end;
  
  if head^.data = value then begin
    lastNode := GetLast;
    current := head;
    head := head^.next;
    lastNode^.next := head;
    Dispose(current);
    writeln('Удален первый элемент (голова списка): ', value);
    write('Нажмите Enter...'); readln;
    Exit;
  end;
  
  previous := head;
  current := head^.next;
  
  while current <> head do begin
    if current^.data = value then begin
      previous^.next := current^.next;
      Dispose(current);
      writeln('Элемент ', value, ' удален');
      write('Нажмите Enter...'); readln;
      Exit;
    end;
    previous := current;
    current := current^.next;
  end;
  
  writeln('Элемент со значением ', value, ' не найден!');
  write('Нажмите Enter...'); readln;
end;

procedure DisplayList;
var
  current: PNode;
  count: Integer;
begin
  ClrScr;
  writeln('=== ВЫВОД СПИСКА ===');
  writeln;
  
  if head = nil then begin
    writeln('Список пуст');
  end
  else begin
    current := head;
    count := 0;
    writeln('Элементы циклического списка:');
    writeln;
    repeat
      count := count + 1;
      write('  ', count:2, '. ', current^.data);
      if current = head then write(' [голова]');
      writeln;
      current := current^.next;
    until current = head;
    writeln;
    writeln('Всего элементов: ', count);
  end;
  
  write('Нажмите Enter...'); readln;
end;

procedure FindElement;
var
  value: string;
  current: PNode;
  position: Integer;
begin
  ClrScr;
  writeln('=== ПОИСК ЭЛЕМЕНТА ===');
  writeln;
  
  if head = nil then begin
    writeln('Список пуст!'); 
    write('Нажмите Enter...'); readln;
    Exit;
  end;
  
  value := ReadNumberString('Введите число для поиска: ');
  
  current := head;
  position := 1;
  repeat
    if current^.data = value then begin
      writeln('Элемент найден!');
      writeln('Позиция в списке: ', position);
      writeln('Значение: ', current^.data);
      write('Нажмите Enter...'); readln;
      Exit;
    end;
    current := current^.next;
    position := position + 1;
  until current = head;
  
  writeln('Элемент ', value, ' не найден');
  write('Нажмите Enter...'); readln;
end;

procedure ClearList;
var
  current, temp: PNode;
begin
  ClrScr;
  writeln('=== ОЧИСТКА СПИСКА ===');
  writeln;
  
  if head = nil then begin
    writeln('Список уже пуст');
  end
  else begin
    current := head^.next;
    while current <> head do begin
      temp := current;
      current := current^.next;
      Dispose(temp);
    end;
    Dispose(head);
    head := nil;
    writeln('Список полностью очищен. Память освобождена.');
  end;
  
  write('Нажмите Enter...'); readln;
end;

begin
  repeat
    ShowMenu;
    case ReadKey of
      'w', 'W', #246, 'ц', 'Ц': HandleNavigation('W');
      's', 'S', #235, 'ы', 'Ы': HandleNavigation('S');
      #13:
        case menuPos of
          mAdd:    AddElement;
          mRemove: RemoveElement;
          mShow:   DisplayList;
          mFind:   FindElement;
          mClear:  ClearList;
          mExit:   begin
                     ClrScr;
                     writeln('Завершение программы...');
                     if head <> nil then ClearList;
                     writeln('Программа завершена.');
                     Break;
                   end;
        end;
    end;
  until false;
end.