unit SphereForm;

{*
  観測地点から見た空の球面（天球）の表示

  地平座標（方位・高度）の球面を外側から見た図を描く。
  座標系は観測者を原点とし、X:東 Y:北 Z:天頂。球の半径は 1。
  方位は北を 0°として東回り、高度は地平線を 0°とする。
*}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.StdCtrls;

type
  // 球面上の点や方向（X:東 Y:北 Z:天頂）
  TVector3 = record
    X, Y, Z: Double;
  end;

const
  PATH_STEPS_PER_HOUR = 6; // 太陽と月の通り道は10分ごとの点を結ぶ
  PATH_LAST = 24 * PATH_STEPS_PER_HOUR;

type
  // 0時から24時までの天体の位置
  TSkyPath = array[0..PATH_LAST] of TVector3;

  TForm4 = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    StatusBar1: TStatusBar;
    Image1: TImage;
    LabelLocation: TLabel;
    ButtonResetView: TButton;
    LabelSun: TLabel;
    LabelMoon: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Panel2Resize(Sender: TObject);
    procedure ButtonResetViewClick(Sender: TObject);
    procedure Image1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Image1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure Image1MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    { Private 宣言 }
    FLatitude: Double;
    FLongitude: Double;
    FDate: TDate;
    FSunPath: TSkyPath;
    FMoonPath: TSkyPath;
    FViewAzimuth: Double;   // 球を眺める位置の方位 [度]
    FViewAltitude: Double;  // 球を眺める位置の高度 [度]
    FDragging: Boolean;
    FLastPos: TPoint;
    procedure ResetView;
    procedure DrawSphere;
    procedure UpdateInfo;
  public
    { Public 宣言 }
    procedure SetObservation(ADate: TDate; Latitude, Longitude: Double);
  end;

var
  Form4: TForm4;

implementation

uses
  System.Types, System.Math, Winapi.GDIPAPI, Winapi.GDIPOBJ, UConsts,
  USunRiseSet, UMoonRiseSet;

{$R *.dfm}

const
  DEFAULT_VIEW_AZIMUTH  = 150.0; // 南南東のやや上から眺める
  DEFAULT_VIEW_ALTITUDE = 20.0;
  DRAG_DEGREES_PER_PIXEL = 0.4;
  GRID_STEP = 30;                // 方位・高度の目盛り線の間隔 [度]
  TIME_ZONE = 9.0;               // 日本標準時
  HOUR_LABEL_STEP = 3;           // 通り道に時刻の文字を添える間隔 [時間]

  // GDI+ の色（$AARRGGBB）
  ARGB_BACKGROUND    = $FFFFFFFF;
  ARGB_SKY           = $FFF1F7FD;
  ARGB_OUTLINE       = $FF7088A0;
  ARGB_GRID_FRONT    = $FF90A8C0;
  ARGB_GRID_BACK     = $FFD4DFEA;
  ARGB_HORIZON_FRONT = $FF2E7D32;
  ARGB_HORIZON_BACK  = $FF8FBF92;
  ARGB_GROUND        = $5081C784; // 半透明
  ARGB_EQUATOR_FRONT = $FFD06000;
  ARGB_EQUATOR_BACK  = $FFF0C8A0;
  ARGB_AXIS          = $FFD06000;
  ARGB_DIRECTION     = $FF5A8A5C;
  ARGB_SUN_FRONT     = $FFE02020;
  ARGB_SUN_BACK      = $FFF0A0A0;
  ARGB_MOON_FRONT    = $FF4040C0;
  ARGB_MOON_BACK     = $FFA8A8E0;

  // 文字の色（TColor）
  COLOR_GRID_TEXT    = TColor($00806850);
  COLOR_HORIZON_TEXT = TColor($00205A1E);
  COLOR_EQUATOR_TEXT = TColor($000050B0);
  COLOR_SUN_TEXT     = TColor($001010B0);
  COLOR_MOON_TEXT    = TColor($00A03030);
  COLOR_BACK_TEXT    = TColor($00B0A8A0); // 裏側にある文字

function Vec(X, Y, Z: Double): TVector3;
begin
  Result.X := X;
  Result.Y := Y;
  Result.Z := Z;
end;

function Scale(const V: TVector3; K: Double): TVector3;
begin
  Result := Vec(V.X * K, V.Y * K, V.Z * K);
end;

// 方位・高度[度]の方向
function Direction(Azimuth, Altitude: Double): TVector3;
var
  sinAz, cosAz, sinAlt, cosAlt: Double;
begin
  SinCos(DegToRad(Azimuth), sinAz, cosAz);
  SinCos(DegToRad(Altitude), sinAlt, cosAlt);
  Result := Vec(cosAlt * sinAz, cosAlt * cosAz, sinAlt);
end;

procedure TForm4.FormCreate(Sender: TObject);
begin
  Panel2.DoubleBuffered := True; // 回転中のちらつきを防ぐ
  SetObservation(Date, BASE_LATITUDE, BASE_LONGITUDE);
  ResetView;
end;

// 日付と観測地点を設定し、太陽と月の通り道を求めて描き直す
procedure TForm4.SetObservation(ADate: TDate; Latitude, Longitude: Double);
var
  i: Integer;
  time: TDateTime;
  azimuth, altitude: Double;
begin
  FDate := ADate;
  FLatitude := EnsureRange(Latitude, -90.0, 90.0);
  FLongitude := Longitude;

  for i := 0 to PATH_LAST do
  begin
    time := Trunc(FDate) + i / PATH_LAST;
    TSunRiseSet.Horizontal(time, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
    FSunPath[i] := Direction(azimuth, altitude);
    TMoonRiseSet.Horizontal(time, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
    FMoonPath[i] := Direction(azimuth, altitude);
  end;

  UpdateInfo;
  DrawSphere;
end;

// 日付・観測地点と、太陽と月の出入りの時刻・方位を上部に表示する
procedure TForm4.UpdateInfo;
var
  sun: TSunRiseSetResult;
  moon: TMoonRiseSetResult;
  sunText, moonText: string;
  azimuth, altitude: Double;
begin
  LabelLocation.Caption := Format('%s　緯度 %.4f°　経度 %.4f°',
    [FormatDateTime(DATE_FORMAT, FDate), FLatitude, FLongitude]);

  sun := TSunRiseSet.Calc(FDate, FLatitude, FLongitude, TIME_ZONE);
  case sun.Kind of
    sePolarDay:   sunText := '白夜';
    sePolarNight: sunText := '極夜';
  else
    TSunRiseSet.Horizontal(sun.Sunrise, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
    sunText := Format('日の出 %s（方位 %.0f°）',
      [FormatDateTime('hh:nn', sun.Sunrise), azimuth]);
    TSunRiseSet.Horizontal(sun.Sunset, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
    sunText := sunText + Format('　日の入り %s（方位 %.0f°）',
      [FormatDateTime('hh:nn', sun.Sunset), azimuth]);
  end;
  LabelSun.Caption := '太陽　' + sunText;

  moon := TMoonRiseSet.Calc(FDate, FLatitude, FLongitude, TIME_ZONE);
  if not (moon.HasRise or moon.HasSet) then
  begin
    if moon.AboveAtStart then
      moonText := '沈まない'
    else
      moonText := '昇らない';
  end
  else
  begin
    moonText := '月の出 なし';
    if moon.HasRise then
    begin
      TMoonRiseSet.Horizontal(moon.Moonrise, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
      moonText := Format('月の出 %s（方位 %.0f°）',
        [FormatDateTime('hh:nn', moon.Moonrise), azimuth]);
    end;
    if moon.HasSet then
    begin
      TMoonRiseSet.Horizontal(moon.Moonset, FLatitude, FLongitude, TIME_ZONE, azimuth, altitude);
      moonText := moonText + Format('　月の入り %s（方位 %.0f°）',
        [FormatDateTime('hh:nn', moon.Moonset), azimuth]);
    end
    else
      moonText := moonText + '　月の入り なし';
  end;
  LabelMoon.Caption := '月　　' + moonText;
end;

procedure TForm4.ResetView;
begin
  FViewAzimuth := DEFAULT_VIEW_AZIMUTH;
  FViewAltitude := DEFAULT_VIEW_ALTITUDE;
  DrawSphere;
end;

procedure TForm4.ButtonResetViewClick(Sender: TObject);
begin
  ResetView;
end;

procedure TForm4.Panel2Resize(Sender: TObject);
begin
  DrawSphere;
end;

procedure TForm4.Image1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then
    Exit;
  FDragging := True;
  FLastPos := Point(X, Y);
end;

// ドラッグした方向へ球の手前側が動くように、眺める位置を変える
procedure TForm4.Image1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if not FDragging then
    Exit;
  // 球の外でボタンを離したなどで、離した通知が来なかった場合
  if not (ssLeft in Shift) then
  begin
    FDragging := False;
    Exit;
  end;

  FViewAzimuth := FViewAzimuth + (X - FLastPos.X) * DRAG_DEGREES_PER_PIXEL;
  FViewAzimuth := FViewAzimuth - Floor(FViewAzimuth / 360.0) * 360.0;
  FViewAltitude := EnsureRange(
    FViewAltitude + (Y - FLastPos.Y) * DRAG_DEGREES_PER_PIXEL, -90.0, 90.0);
  FLastPos := Point(X, Y);
  DrawSphere;
end;

procedure TForm4.Image1MouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    FDragging := False;
end;

procedure TForm4.DrawSphere;
var
  bmp: TBitmap;
  g: TGPGraphics;
  center: TPointF;
  radius: Double;
  textHeight: Integer;
  viewRight, viewUp, viewFront: TVector3; // 画面の右・上・手前の向き

  function Dot(const A, B: TVector3): Double;
  begin
    Result := A.X * B.X + A.Y * B.Y + A.Z * B.Z;
  end;

  function Project(const P: TVector3): TPointF;
  begin
    Result := PointF(center.X + radius * Dot(P, viewRight),
                     center.Y - radius * Dot(P, viewUp));
  end;

  function IsFront(const P: TVector3): Boolean;
  begin
    Result := Dot(P, viewFront) >= 0;
  end;

  // 中心 C、直交する半径 U・V の円のうち、手前側または裏側だけを描く
  procedure DrawCircle(const C, U, V: TVector3; Front: Boolean; Color: ARGB;
    Width: Single);
  const
    SEGMENTS = 180;
  var
    pen: TGPPen;
    points: array[0..SEGMENTS] of TGPPointF;
    count, i: Integer;
    s, t: Double;
    p: TVector3;
    q: TPointF;

    procedure Flush;
    begin
      if count >= 2 then
        g.DrawLines(pen, PGPPointF(@points[0]), count);
      count := 0;
    end;

  begin
    pen := TGPPen.Create(Color, Width);
    try
      count := 0;
      for i := 0 to SEGMENTS do
      begin
        SinCos(2 * Pi * i / SEGMENTS, s, t);
        p := Vec(C.X + U.X * t + V.X * s, C.Y + U.Y * t + V.Y * s,
                 C.Z + U.Z * t + V.Z * s);
        if IsFront(p) = Front then
        begin
          q := Project(p);
          points[count] := MakePoint(Single(q.X), Single(q.Y));
          Inc(count);
        end
        else
          Flush;
      end;
      Flush;
    finally
      pen.Free;
    end;
  end;

  procedure DrawSegment(const A, B: TVector3; Color: ARGB; Width: Single;
    Dashed: Boolean = False);
  var
    pen: TGPPen;
    p, q: TPointF;
  begin
    pen := TGPPen.Create(Color, Width);
    try
      if Dashed then
        pen.SetDashStyle(DashStyleDash);
      p := Project(A);
      q := Project(B);
      g.DrawLine(pen, Single(p.X), Single(p.Y), Single(q.X), Single(q.Y));
    finally
      pen.Free;
    end;
  end;

  procedure FillEllipse(RadiusX, RadiusY: Double; Color: ARGB);
  var
    brush: TGPSolidBrush;
  begin
    brush := TGPSolidBrush.Create(Color);
    try
      g.FillEllipse(brush, Single(center.X - RadiusX), Single(center.Y - RadiusY),
        Single(RadiusX * 2), Single(RadiusY * 2));
    finally
      brush.Free;
    end;
  end;

  // 球面上の線（目盛り線、天の赤道、地平線）
  procedure DrawSurface(Front: Boolean);
  var
    i: Integer;
    s, t: Double;
    gridColor, equatorColor, horizonColor: ARGB;
  begin
    if Front then
    begin
      gridColor := ARGB_GRID_FRONT;
      equatorColor := ARGB_EQUATOR_FRONT;
      horizonColor := ARGB_HORIZON_FRONT;
    end
    else
    begin
      gridColor := ARGB_GRID_BACK;
      equatorColor := ARGB_EQUATOR_BACK;
      horizonColor := ARGB_HORIZON_BACK;
    end;

    // 高度の線（地平線は後で描く）
    for i := -90 div GRID_STEP + 1 to 90 div GRID_STEP - 1 do
      if i <> 0 then
      begin
        SinCos(DegToRad(i * GRID_STEP), s, t);
        DrawCircle(Vec(0, 0, s), Vec(t, 0, 0), Vec(0, t, 0), Front, gridColor, 1);
      end;
    // 方位の線（向かい合う2方位で1つの円になる）
    for i := 0 to 180 div GRID_STEP - 1 do
      DrawCircle(Vec(0, 0, 0), Direction(i * GRID_STEP, 0), Vec(0, 0, 1),
        Front, gridColor, 1);

    // 天の赤道（天の北極と直交する大円）。傾きは緯度で決まる
    SinCos(DegToRad(FLatitude), s, t);
    DrawCircle(Vec(0, 0, 0), Vec(1, 0, 0), Vec(0, s, -t), Front, equatorColor, 2);

    DrawCircle(Vec(0, 0, 0), Vec(1, 0, 0), Vec(0, 1, 0), Front, horizonColor, 2.5);
  end;

  // 天の北極と南極を結ぶ軸のうち、地平面の上側または下側
  procedure DrawAxis(Above: Boolean);
  var
    pole: TVector3;
  begin
    pole := Direction(0, FLatitude);
    if (pole.Z >= 0) <> Above then
      pole := Scale(pole, -1);
    DrawSegment(Vec(0, 0, 0), pole, ARGB_AXIS, 1.5, True);
  end;

  // 地平面。東西と南北の線も引く
  procedure DrawGround;
  begin
    FillEllipse(radius, radius * Abs(Sin(DegToRad(FViewAltitude))), ARGB_GROUND);
    DrawSegment(Direction(0, 0), Direction(180, 0), ARGB_DIRECTION, 1);
    DrawSegment(Direction(90, 0), Direction(270, 0), ARGB_DIRECTION, 1);
  end;

  procedure DrawDot(const P: TVector3; Color: ARGB; Size: Double);
  var
    brush: TGPSolidBrush;
    q: TPointF;
  begin
    brush := TGPSolidBrush.Create(Color);
    try
      q := Project(P);
      g.FillEllipse(brush, Single(q.X - Size / 2), Single(q.Y - Size / 2),
        Single(Size), Single(Size));
    finally
      brush.Free;
    end;
  end;

  // 天体の通り道のうち、球の手前側または裏側だけを描く。
  // 地平線上は太い線と1時間ごとの点、地平線下は細い破線にする
  procedure DrawPath(const Path: TSkyPath; Front: Boolean; Color: ARGB);
  var
    penAbove, penBelow, pen, nextPen: TGPPen;
    points: array[0..PATH_LAST] of TGPPointF;
    count, i: Integer;
    middle: TVector3;

    procedure Flush;
    begin
      if count >= 2 then
        g.DrawLines(pen, PGPPointF(@points[0]), count);
      count := 0;
    end;

    procedure AddPoint(const P: TVector3);
    var
      q: TPointF;
    begin
      q := Project(P);
      points[count] := MakePoint(Single(q.X), Single(q.Y));
      Inc(count);
    end;

  begin
    penBelow := nil;
    penAbove := TGPPen.Create(Color, 3);
    try
      penBelow := TGPPen.Create(Color, 1);
      penBelow.SetDashStyle(DashStyleDash);

      pen := nil;
      count := 0;
      for i := 0 to PATH_LAST - 1 do
      begin
        middle := Vec((Path[i].X + Path[i + 1].X) / 2, (Path[i].Y + Path[i + 1].Y) / 2,
          (Path[i].Z + Path[i + 1].Z) / 2);
        if IsFront(middle) <> Front then
          nextPen := nil
        else if middle.Z >= 0 then
          nextPen := penAbove
        else
          nextPen := penBelow;

        if nextPen <> pen then
        begin
          Flush;
          pen := nextPen;
        end;
        if pen <> nil then
        begin
          if count = 0 then
            AddPoint(Path[i]);
          AddPoint(Path[i + 1]);
        end;
      end;
      Flush;
    finally
      penBelow.Free;
      penAbove.Free;
    end;

    for i := 0 to 23 do
      if (Path[i * PATH_STEPS_PER_HOUR].Z >= 0)
        and (IsFront(Path[i * PATH_STEPS_PER_HOUR]) = Front) then
        DrawDot(Path[i * PATH_STEPS_PER_HOUR], Color, textHeight * 0.5);
  end;

  // 点 P の位置を中心に文字を書く。OffsetY は文字の高さを 1 とした下方向のずれ
  procedure DrawLabel(const P: TVector3; const Text: string; Color: TColor;
    Bold: Boolean = False; OffsetY: Double = 0);
  var
    q: TPointF;
    size: TSize;
    cv: TCanvas;
  begin
    cv := bmp.Canvas;
    if IsFront(P) then
      cv.Font.Color := Color
    else
      cv.Font.Color := COLOR_BACK_TEXT;
    if Bold then
      cv.Font.Style := [fsBold]
    else
      cv.Font.Style := [];
    size := cv.TextExtent(Text);
    q := Project(P);
    cv.TextOut(Round(q.X - size.cx / 2),
      Round(q.Y - size.cy / 2 + OffsetY * size.cy), Text);
  end;

  // 地平線上の通り道に時刻を添え、いちばん高い位置に天体の名前を書く
  procedure DrawPathLabels(const Path: TSkyPath; const Name: string; Color: TColor);
  var
    i, top: Integer;
  begin
    top := 0;
    for i := 1 to PATH_LAST do
      if Path[i].Z > Path[top].Z then
        top := i;
    if Path[top].Z >= 0 then
      DrawLabel(Path[top], Name, Color, True, -0.9);

    i := 0;
    while i < 24 do
    begin
      if Path[i * PATH_STEPS_PER_HOUR].Z >= 0 then
        DrawLabel(Path[i * PATH_STEPS_PER_HOUR], Format('%d時', [i]), Color, False, 0.9);
      Inc(i, HOUR_LABEL_STEP);
    end;
  end;

  procedure DrawLabels;
  const
    CARDINALS: array[0..3] of string = ('北', '東', '南', '西');
  var
    i, labelAzimuth: Integer;
    s, t: Double;
    pole: TVector3;
  begin
    bmp.Canvas.Brush.Style := bsClear;
    bmp.Canvas.Font.Assign(Font);
    bmp.Canvas.Font.Height := -textHeight;

    // 高度の数字は、いちばん手前に見えている方位の線に添える
    labelAzimuth := Round(FViewAzimuth / GRID_STEP) * GRID_STEP;
    for i := -90 div GRID_STEP + 1 to 90 div GRID_STEP - 1 do
      if i <> 0 then
        DrawLabel(Direction(labelAzimuth, i * GRID_STEP),
          Format('%d°', [i * GRID_STEP]), COLOR_GRID_TEXT);

    // 方位の数字（東西南北は文字で示す）
    for i := 0 to 360 div GRID_STEP - 1 do
      if (i * GRID_STEP) mod 90 <> 0 then
        DrawLabel(Scale(Direction(i * GRID_STEP, 0), 1.08),
          Format('%d°', [i * GRID_STEP]), COLOR_HORIZON_TEXT);

    // 天の赤道の名前は、南（南半球では北）と西の中間あたりに添える
    SinCos(DegToRad(FLatitude), s, t);
    DrawLabel(Scale(Vec(-1, -s, t), Sqrt(0.5)), '天の赤道',
      COLOR_EQUATOR_TEXT, False, -0.8);

    pole := Direction(0, FLatitude);
    DrawLabel(pole, '天の北極', COLOR_EQUATOR_TEXT, False, -0.9);
    DrawLabel(Scale(pole, -1), '天の南極', COLOR_EQUATOR_TEXT, False, 0.9);

    DrawLabel(Vec(0, 0, 0), '観測者', COLOR_HORIZON_TEXT, False, 0.9);

    DrawPathLabels(FMoonPath, '月', COLOR_MOON_TEXT);
    DrawPathLabels(FSunPath, '太陽', COLOR_SUN_TEXT);

    bmp.Canvas.Font.Height := -Round(textHeight * 1.3);
    DrawLabel(Vec(0, 0, 1), '天頂', COLOR_GRID_TEXT, True, -0.8);
    DrawLabel(Vec(0, 0, -1), '天底', COLOR_GRID_TEXT, True, 0.8);
    for i := 0 to 3 do
      DrawLabel(Scale(Direction(i * 90, 0), 1.1), CARDINALS[i],
        COLOR_HORIZON_TEXT, True);
  end;

var
  sinAz, cosAz, sinAlt, cosAlt: Double;
  fromAbove: Boolean;
  outline: TGPPen;
  pole: TVector3;
begin
  StatusBar1.SimpleText := Format(
    '視点　方位 %.0f°　高度 %.0f°　（球をドラッグすると回転します）',
    [FViewAzimuth, FViewAltitude]);

  textHeight := Round(Abs(Font.Height) * 1.3);
  center := PointF(Image1.Width / 2, Image1.Height / 2);
  // 球の外側に出る文字の分を空ける
  radius := (Min(Image1.Width, Image1.Height) / 2 - textHeight * 1.5) / 1.1;
  if radius < 20 then
    Exit;

  SinCos(DegToRad(FViewAzimuth), sinAz, cosAz);
  SinCos(DegToRad(FViewAltitude), sinAlt, cosAlt);
  viewFront := Vec(cosAlt * sinAz, cosAlt * cosAz, sinAlt);
  viewRight := Vec(-cosAz, sinAz, 0);
  viewUp := Vec(-sinAlt * sinAz, -sinAlt * cosAz, cosAlt);
  fromAbove := FViewAltitude >= 0;

  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    bmp.SetSize(Image1.Width, Image1.Height);

    g := TGPGraphics.Create(bmp.Canvas.Handle);
    try
      g.SetSmoothingMode(SmoothingModeAntiAlias);
      g.Clear(ARGB_BACKGROUND);
      FillEllipse(radius, radius, ARGB_SKY);

      // 奥にあるものから順に描く
      DrawSurface(False);
      DrawPath(FMoonPath, False, ARGB_MOON_BACK);
      DrawPath(FSunPath, False, ARGB_SUN_BACK);
      DrawAxis(not fromAbove);
      DrawGround;
      DrawAxis(fromAbove);
      DrawDot(Vec(0, 0, 0), ARGB_HORIZON_FRONT, textHeight * 0.5);
      DrawSurface(True);
      DrawPath(FMoonPath, True, ARGB_MOON_FRONT);
      DrawPath(FSunPath, True, ARGB_SUN_FRONT);

      outline := TGPPen.Create(ARGB_OUTLINE, 1.5);
      try
        g.DrawEllipse(outline, Single(center.X - radius), Single(center.Y - radius),
          Single(radius * 2), Single(radius * 2));
      finally
        outline.Free;
      end;

      pole := Direction(0, FLatitude);
      DrawDot(pole, ARGB_AXIS, textHeight * 0.4);
      DrawDot(Scale(pole, -1), ARGB_AXIS, textHeight * 0.4);
      DrawDot(Vec(0, 0, 1), ARGB_OUTLINE, textHeight * 0.4);
      DrawDot(Vec(0, 0, -1), ARGB_OUTLINE, textHeight * 0.4);
    finally
      g.Free;
    end;

    DrawLabels;
    Image1.Picture.Assign(bmp);
  finally
    bmp.Free;
  end;
end;

end.
