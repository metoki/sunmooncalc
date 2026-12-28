unit GraphForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Samples.Spin,
  Vcl.StdCtrls, USunRiseSet, Vcl.Mask;

type
  TForm3 = class(TForm)
    Image1: TImage;
    Panel1: TPanel;
    Label2: TLabel;
    EditLongitude: TEdit;
    Label3: TLabel;
    EditLatitude: TEdit;
    SpinEditYear: TSpinEdit;
    ButtonUpdate: TButton;
    GroupBoxMini: TGroupBox;
    GroupBox1: TGroupBox;
    LabeledEdit1: TLabeledEdit;
    LabeledEdit2: TLabeledEdit;
    LabeledEditSunRiseMin: TLabeledEdit;
    LabeledEdit3: TLabeledEdit;
    LabeledEditSunsetMin: TLabeledEdit;
    LabeledEdit5: TLabeledEdit;
    procedure SpinEditYearChange(Sender: TObject);
    procedure Image1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure Image1MouseLeave(Sender: TObject);
    procedure ButtonUpdateClick(Sender: TObject);
  private
    { Private 宣言 }
    FPlotRect: TRect;  // 軸に囲まれた描画領域
    FYear: Integer;    // 横軸の対象年
    FResults: TArray<TSunRiseSetResult>; // 描画中の1年分の計算結果（添字0 = 1月1日）
    FHintWindow: THintWindow;  // 日付と時刻の吹き出し
    FHintDay: Integer;         // 吹き出しを表示中の日（-1 = 非表示）
    FHintIsSunrise: Boolean;
    function EventHour(Day: Integer; IsSunrise: Boolean; out Hour: Double): Boolean;
    procedure HidePointHint;
    function DayToX(DayIndex: Double): Integer;
    function HourToY(Hour: Double): Integer;
    function TryGetLocation(out Lat, Lon: Double): Boolean;
    function DayLengthHour(Day: Integer): Double;
    procedure UpdateMinMax;
    procedure DrawAxes;
    procedure DrawSunRiseSet(cv: TCanvas);
  protected
    procedure Resize; override;
    procedure DoHide; override;
  public
    { Public 宣言 }
    constructor Create(AOwner: TComponent); override;
    procedure SetTargetDate(ADate: TDate);
  end;

var
  Form3: TForm3;

implementation

uses
  System.Types, System.DateUtils, UConsts;

{$R *.dfm}

const
  HOURS_PER_DAY = 24;
  COLOR_DAY_LINE   = TColor($00E8E8E8); // 1日ごとの区切り線
  COLOR_MONTH_LINE = TColor($00A0A0A0); // 月初の区切り線
  COLOR_HOUR_LINE  = TColor($00C0C0C0); // 1時間ごとの区切り線
  COLOR_SUNRISE    = TColor($000060E0); // 日の出（橙）
  COLOR_SUNSET     = TColor($00C05000); // 日の入り（青）
  COLOR_RISE_MIN   = TColor($00308000); // 日の出が最小の日（緑）
  COLOR_RISE_MAX   = TColor($00A00090); // 日の出が最大の日（紫）
  COLOR_LENGTH_MIN = TColor($00404040); // 昼間時間が最小の日（濃い灰）
  COLOR_LENGTH_MAX = TColor($004000D0); // 昼間時間が最大の日（赤）
  TIME_ZONE_JST    = 9.0;               // 日本標準時(UTC+9)

constructor TForm3.Create(AOwner: TComponent);
begin
  // フォーム読込中に Resize が呼ばれても使えるよう、先に設定する
  FYear := YearOf(Date);
  FHintDay := -1;
  inherited Create(AOwner);
  FHintWindow := THintWindow.Create(Self);
  FHintWindow.Color := clInfoBk;
end;

procedure TForm3.DoHide;
begin
  HidePointHint;
  inherited;
end;

procedure TForm3.HidePointHint;
begin
  if FHintDay < 0 then
    Exit;
  FHintDay := -1;
  FHintWindow.ReleaseHandle;
end;

procedure TForm3.Image1MouseLeave(Sender: TObject);
begin
  HidePointHint;
end;

// 日の出・日の入りの線にマウスを置いたら、その日付と時刻を表示する
procedure TForm3.Image1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
const
  HIT_DISTANCE = 8; // 線に反応する距離（96dpi でのピクセル数）
var
  day, bestDay, dist, bestDist, tol: Integer;
  isSunrise, bestIsSunrise: Boolean;
  h, bestHour: Double;
  text: string;
  r: TRect;
  p: TPoint;
begin
  // マウスに最も近い点を探す
  tol := MulDiv(HIT_DISTANCE, CurrentPPI, 96);
  bestDay := -1;
  bestDist := tol * tol + 1;
  bestIsSunrise := False;
  bestHour := 0;
  for day := 0 to High(FResults) do
  begin
    if Abs(DayToX(day) - X) > tol then
      Continue;
    for isSunrise := False to True do
    begin
      if not EventHour(day, isSunrise, h) then
        Continue;
      dist := Sqr(DayToX(day) - X) + Sqr(HourToY(h) - Y);
      if dist < bestDist then
      begin
        bestDist := dist;
        bestDay := day;
        bestIsSunrise := isSunrise;
        bestHour := h;
      end;
    end;
  end;

  if bestDay < 0 then
  begin
    HidePointHint;
    Exit;
  end;
  // 同じ点の上にいる間は表示し直さない（ちらつき防止）
  if (bestDay = FHintDay) and (bestIsSunrise = FHintIsSunrise) then
    Exit;

  if bestIsSunrise then
    text := '日の出 '
  else
    text := '日の入り ';
  text := FormatDateTime(DATE_FORMAT, EncodeDate(FYear, 1, 1) + bestDay) +
    sLineBreak + text + FormatDateTime('hh:nn:ss', bestHour / HOURS_PER_DAY);

  p := Image1.ClientToScreen(Point(DayToX(bestDay), HourToY(bestHour)));
  r := FHintWindow.CalcHintRect(Screen.Width, text, nil);
  r.Offset(p.X + tol * 2, p.Y + tol * 2);
  FHintWindow.ActivateHint(r, text);
  FHintDay := bestDay;
  FHintIsSunrise := bestIsSunrise;
end;

// 指定日の年を SpinEditYear に設定し、その年で軸を描き直す
procedure TForm3.SetTargetDate(ADate: TDate);
begin
  SpinEditYear.Value := YearOf(ADate);
  // MinValue～MaxValue に丸められた後の値を使い、表示と軸の年をそろえる
  FYear := SpinEditYear.Value;
  DrawAxes;
end;

// 年が変更されたら、その年で軸を描き直す
procedure TForm3.SpinEditYearChange(Sender: TObject);
var
  y: Integer;
begin
  // 入力途中の値（空欄や範囲外の年）では描き直さない
  if not TryStrToInt(SpinEditYear.Text, y) then
    Exit;
  if (y < SpinEditYear.MinValue) or (y > SpinEditYear.MaxValue) then
    Exit;

  FYear := y;
  DrawAxes;
end;

// 入力欄の緯度・経度を取り出す。数値でない、または範囲外なら False
function TForm3.TryGetLocation(out Lat, Lon: Double): Boolean;
begin
  Lat := 0;
  Lon := 0;
  Result := TryStrToFloat(EditLatitude.Text, Lat) and
    TryStrToFloat(EditLongitude.Text, Lon) and
    (Abs(Lat) <= 90) and (Abs(Lon) <= 180);
end;

// 入力欄の年・緯度・経度で計算し直してグラフを描き直す
procedure TForm3.ButtonUpdateClick(Sender: TObject);
var
  lat, lon: Double;
begin
  if not TryGetLocation(lat, lon) then
  begin
    ShowMessage('緯度は -90～90、経度は -180～180 の数値で入力してください。');
    Exit;
  end;

  FYear := SpinEditYear.Value;
  DrawAxes;
end;

procedure TForm3.Resize;
begin
  inherited;
  DrawAxes;
end;

// 年初からの経過日数（1月1日 0時 = 0）を X 座標に変換
function TForm3.DayToX(DayIndex: Double): Integer;
begin
  Result := FPlotRect.Left +
    Round(DayIndex * FPlotRect.Width / DaysInAYear(FYear));
end;

// 時刻（0～24）を Y 座標に変換。0時が下端、24時が上端
function TForm3.HourToY(Hour: Double): Integer;
begin
  Result := FPlotRect.Bottom - Round(Hour * FPlotRect.Height / HOURS_PER_DAY);
end;

// 日の出（または日の入り）の時刻を 0～24 時で返す。白夜・極夜の日は False
function TForm3.EventHour(Day: Integer; IsSunrise: Boolean; out Hour: Double): Boolean;
var
  t: TDateTime;
begin
  Hour := 0;
  Result := FResults[Day].Kind = seNormal;
  if not Result then
    Exit;

  if IsSunrise then
    t := FResults[Day].Sunrise
  else
    t := FResults[Day].Sunset;

  // 日本から離れた地点では前後の日にずれるため、0～24時に収める
  Hour := (t - (EncodeDate(FYear, 1, 1) + Day)) * HOURS_PER_DAY;
  while Hour < 0 do
    Hour := Hour + HOURS_PER_DAY;
  while Hour >= HOURS_PER_DAY do
    Hour := Hour - HOURS_PER_DAY;
end;

// 昼間時間（日の出から日の入りまで）。白夜の日は24時間、極夜の日は0時間とする
function TForm3.DayLengthHour(Day: Integer): Double;
begin
  case FResults[Day].Kind of
    sePolarDay:   Result := HOURS_PER_DAY;
    sePolarNight: Result := 0;
  else
    Result := (FResults[Day].Sunset - FResults[Day].Sunrise) * HOURS_PER_DAY;
  end;
end;

// 表示中の1年の日の出・日の入り・昼間時間の最小値と最大値を表示し、
// その日付を見出しに添える。該当する日がない項目は空欄にする
procedure TForm3.UpdateMinMax;
type
  TItem = (itSunrise, itSunset, itDayLength);
var
  minHour, maxHour: array[TItem] of Double;
  minDay, maxDay: array[TItem] of Integer; // 最小・最大になった日（同じ値なら最初の日）
  found: array[TItem] of Boolean;
  item: TItem;
  day: Integer;
  h: Double;

  procedure AddValue(AItem: TItem; Value: Double);
  begin
    if not found[AItem] or (Value < minHour[AItem]) then
    begin
      minHour[AItem] := Value;
      minDay[AItem] := day;
    end;
    if not found[AItem] or (Value > maxHour[AItem]) then
    begin
      maxHour[AItem] := Value;
      maxDay[AItem] := day;
    end;
    found[AItem] := True;
  end;

  // 欄に時刻、見出しに日付を表示する
  procedure ShowItem(Edit: TLabeledEdit; AItem: TItem; Hour: Double; DayIndex: Integer);
  const
    ITEM_NAMES: array[TItem] of string = ('日の出', '日の入り', '昼間時間');
  var
    sec: Integer;
  begin
    if not found[AItem] then
    begin
      Edit.Text := '';
      Edit.EditLabel.Caption := ITEM_NAMES[AItem];
      Exit;
    end;
    // 白夜の昼間時間 24:00:00 も表せるよう、FormatDateTime は使わない
    sec := Trunc(Hour * SecsPerHour + 0.0005);
    Edit.Text := Format('%.2d:%.2d:%.2d',
      [sec div SecsPerHour, sec div SecsPerMin mod MinsPerHour, sec mod SecsPerMin]);
    Edit.EditLabel.Caption := ITEM_NAMES[AItem] +
      FormatDateTime(' m"/"d', EncodeDate(FYear, 1, 1) + DayIndex);
  end;

begin
  for item := Low(TItem) to High(TItem) do
  begin
    minHour[item] := 0;
    maxHour[item] := 0;
    minDay[item] := 0;
    maxDay[item] := 0;
    found[item] := False;
  end;

  for day := 0 to High(FResults) do
  begin
    if EventHour(day, True, h) then
      AddValue(itSunrise, h);
    if EventHour(day, False, h) then
      AddValue(itSunset, h);
    AddValue(itDayLength, DayLengthHour(day));
  end;

  // 最小値
  ShowItem(LabeledEditSunRiseMin, itSunrise, minHour[itSunrise], minDay[itSunrise]);
  ShowItem(LabeledEditSunsetMin, itSunset, minHour[itSunset], minDay[itSunset]);
  ShowItem(LabeledEdit5, itDayLength, minHour[itDayLength], minDay[itDayLength]);
  // 最大値
  ShowItem(LabeledEdit1, itSunrise, maxHour[itSunrise], maxDay[itSunrise]);
  ShowItem(LabeledEdit2, itSunset, maxHour[itSunset], maxDay[itSunset]);
  ShowItem(LabeledEdit3, itDayLength, maxHour[itDayLength], maxDay[itDayLength]);
end;

// EditLatitude / EditLongitude の地点について、FYear の1月1日から12月31日までの
// 日の出・日の入り時刻を折れ線で描画
procedure TForm3.DrawSunRiseSet(cv: TCanvas);
var
  lat, lon: Double;
  firstDay: TDateTime;
  i, th, legendX: Integer;

  procedure DrawLegend(const Caption: string; Color: TColor);
  begin
    cv.Pen.Color := Color;
    cv.MoveTo(legendX, th);
    cv.LineTo(legendX + th, th);
    Inc(legendX, th + th div 3);
    cv.TextOut(legendX, th div 2, Caption);
    Inc(legendX, cv.TextWidth(Caption) + th);
  end;

  procedure DrawCurve(IsSunrise: Boolean; Color: TColor);
  var
    day, x, y: Integer;
    h, prevH: Double;
    connected: Boolean;
  begin
    cv.Pen.Color := Color;
    connected := False;
    prevH := 0;
    for day := 0 to High(FResults) do
    begin
      // 白夜・極夜の日は時刻がないので線を切る
      if not EventHour(day, IsSunrise, h) then
      begin
        connected := False;
        Continue;
      end;

      x := DayToX(day);
      y := HourToY(h);
      // 0時をまたいだ所は、上端と下端を結ばないように線を切る
      if connected and (Abs(h - prevH) < HOURS_PER_DAY / 2) then
        cv.LineTo(x, y)
      else
        cv.MoveTo(x, y);
      connected := True;
      prevH := h;
    end;
  end;

  // 指定日に、日の出から日の入りまでの直線を引く
  procedure DrawDayLine(DayIndex: Integer; Color: TColor);
  var
    x: Integer;
    rise, sunset: Double;
  begin
    cv.Pen.Color := Color;
    x := DayToX(DayIndex);
    if not EventHour(DayIndex, True, rise) or
       not EventHour(DayIndex, False, sunset) then
    begin
      // 白夜の日は一日中、極夜の日は線なし
      if FResults[DayIndex].Kind = sePolarDay then
      begin
        cv.MoveTo(x, HourToY(0));
        cv.LineTo(x, HourToY(HOURS_PER_DAY));
      end;
      Exit;
    end;

    cv.MoveTo(x, HourToY(rise));
    if sunset < rise then
    begin
      // 日の入りが0時を過ぎる地点では、上端で折り返して下端から続ける
      cv.LineTo(x, HourToY(HOURS_PER_DAY));
      cv.MoveTo(x, HourToY(0));
    end;
    cv.LineTo(x, HourToY(sunset));
  end;

  // 日の出（または昼間時間）が最小・最大の日に直線を引く。同じ値なら最初の日とする
  procedure DrawExtremes(IsDayLength: Boolean; MinColor, MaxColor: TColor);
  var
    day, minDay, maxDay: Integer;
    v, minValue, maxValue: Double;
  begin
    minDay := -1;
    maxDay := -1;
    minValue := 0;
    maxValue := 0;
    for day := 0 to High(FResults) do
    begin
      if IsDayLength then
        v := DayLengthHour(day)
      else if not EventHour(day, True, v) then
        Continue;

      if (minDay < 0) or (v < minValue) then
      begin
        minDay := day;
        minValue := v;
      end;
      if (maxDay < 0) or (v > maxValue) then
      begin
        maxDay := day;
        maxValue := v;
      end;
    end;
    if minDay < 0 then
      Exit;

    DrawDayLine(minDay, MinColor);
    DrawDayLine(maxDay, MaxColor);
  end;

begin
  // 緯度・経度が正しくないときは軸だけを表示する
  if not TryGetLocation(lat, lon) then
    Exit;

  firstDay := EncodeDate(FYear, 1, 1);
  SetLength(FResults, DaysInAYear(FYear));
  for i := 0 to High(FResults) do
    FResults[i] := TSunRiseSet.Calc(firstDay + i, lat, lon, TIME_ZONE_JST);

  cv.Pen.Style := psSolid;
  cv.Pen.Width := 3;
  DrawExtremes(False, COLOR_RISE_MIN, COLOR_RISE_MAX);
  DrawExtremes(True, COLOR_LENGTH_MIN, COLOR_LENGTH_MAX);
  cv.Pen.Width := 2;
  DrawCurve(True, COLOR_SUNRISE);
  DrawCurve(False, COLOR_SUNSET);

  // 凡例（グラフの上の余白）
  th := cv.TextHeight('0');
  legendX := FPlotRect.Left;
  DrawLegend('日の出', COLOR_SUNRISE);
  DrawLegend('日の入り', COLOR_SUNSET);
  cv.Pen.Width := 3;
  DrawLegend('日の出 最小', COLOR_RISE_MIN);
  DrawLegend('日の出 最大', COLOR_RISE_MAX);
  DrawLegend('昼間 最小', COLOR_LENGTH_MIN);
  DrawLegend('昼間 最大', COLOR_LENGTH_MAX);
  cv.Pen.Width := 1;
end;

// 縦軸（24時間）、横軸（1年）と区切り線、日の出・日の入りを描画
procedure TForm3.DrawAxes;
var
  bmp: TBitmap;
  cv: TCanvas;
  day, hour, month, x, y, th: Integer;
  s: string;
begin
  if (Image1 = nil) or (Image1.Width <= 0) or (Image1.Height <= 0) then
    Exit;

  // 描き直すと点の位置が変わるので、吹き出しと前回の結果を消す
  HidePointHint;
  FResults := nil;

  bmp := TBitmap.Create;
  try
    bmp.SetSize(Image1.Width, Image1.Height);
    cv := bmp.Canvas;
    cv.Brush.Color := clWhite;
    cv.FillRect(Rect(0, 0, bmp.Width, bmp.Height));
    cv.Font.Assign(Font);
    th := cv.TextHeight('0');

    // 目盛り文字と凡例の分だけ余白をとる
    FPlotRect := Rect(cv.TextWidth('24:00') + th, th * 2,
      bmp.Width - th, bmp.Height - th * 2);

    if (FPlotRect.Right > FPlotRect.Left) and
       (FPlotRect.Bottom > FPlotRect.Top) then
    begin
      cv.Brush.Style := bsClear; // 破線の隙間と文字の背景を透過
      cv.Pen.Width := 1;         // 破線は幅1のときだけ有効
      cv.Pen.Style := psDash;

      // 日付軸：1日ごとの区切り線
      cv.Pen.Color := COLOR_DAY_LINE;
      for day := 1 to DaysInAYear(FYear) - 1 do
      begin
        x := DayToX(day);
        cv.MoveTo(x, FPlotRect.Top);
        cv.LineTo(x, FPlotRect.Bottom);
      end;

      // 時間軸：1時間ごとの区切り線と目盛り
      cv.Pen.Color := COLOR_HOUR_LINE;
      for hour := 0 to HOURS_PER_DAY do
      begin
        y := HourToY(hour);
        cv.MoveTo(FPlotRect.Left, y);
        cv.LineTo(FPlotRect.Right, y);
        s := Format('%d:00', [hour]);
        cv.TextOut(FPlotRect.Left - cv.TextWidth(s) - th div 3,
          y - th div 2, s);
      end;

      // 月初の線は濃くし、月名を表示
      cv.Pen.Color := COLOR_MONTH_LINE;
      for month := 1 to MonthsPerYear do
      begin
        x := DayToX(DayOfTheYear(EncodeDate(FYear, month, 1)) - 1);
        cv.MoveTo(x, FPlotRect.Top);
        cv.LineTo(x, FPlotRect.Bottom);
        cv.TextOut(x, FPlotRect.Bottom + th div 3, Format('%d月', [month]));
      end;

      DrawSunRiseSet(cv);

      // 縦軸と横軸（実線）
      cv.Pen.Style := psSolid;
      cv.Pen.Color := clBlack;
      cv.MoveTo(FPlotRect.Left, FPlotRect.Top);
      cv.LineTo(FPlotRect.Left, FPlotRect.Bottom);
      cv.LineTo(FPlotRect.Right, FPlotRect.Bottom);
    end;

    Image1.Picture.Assign(bmp);

    // 最小値と最大値の表示もグラフに合わせて更新する
    UpdateMinMax;
  finally
    bmp.Free;
  end;
end;

end.
