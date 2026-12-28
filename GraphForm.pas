unit GraphForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Samples.Spin,
  Vcl.StdCtrls;

type
  TForm3 = class(TForm)
    Image1: TImage;
    Panel1: TPanel;
    Label2: TLabel;
    EditLongitude: TEdit;
    Label3: TLabel;
    EditLatitude: TEdit;
    SpinEditYear: TSpinEdit;
  private
    { Private 宣言 }
    FPlotRect: TRect;  // 軸に囲まれた描画領域
    FYear: Integer;    // 横軸の対象年
    function DayToX(DayIndex: Double): Integer;
    function HourToY(Hour: Double): Integer;
    procedure DrawAxes;
  protected
    procedure Resize; override;
  public
    { Public 宣言 }
    constructor Create(AOwner: TComponent); override;
  end;

var
  Form3: TForm3;

implementation

uses
  System.DateUtils;

{$R *.dfm}

const
  HOURS_PER_DAY = 24;
  COLOR_DAY_LINE   = TColor($00E8E8E8); // 1日ごとの区切り線
  COLOR_MONTH_LINE = TColor($00A0A0A0); // 月初の区切り線
  COLOR_HOUR_LINE  = TColor($00C0C0C0); // 1時間ごとの区切り線

constructor TForm3.Create(AOwner: TComponent);
begin
  // フォーム読込中に Resize が呼ばれても使えるよう、先に設定する
  FYear := YearOf(Date);
  inherited Create(AOwner);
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

// 縦軸（24時間）、横軸（1年）と区切り線を描画
procedure TForm3.DrawAxes;
var
  bmp: TBitmap;
  cv: TCanvas;
  day, hour, month, x, y, th: Integer;
  s: string;
begin
  if (Image1 = nil) or (Image1.Width <= 0) or (Image1.Height <= 0) then
    Exit;

  bmp := TBitmap.Create;
  try
    bmp.SetSize(Image1.Width, Image1.Height);
    cv := bmp.Canvas;
    cv.Brush.Color := clWhite;
    cv.FillRect(Rect(0, 0, bmp.Width, bmp.Height));
    cv.Font.Assign(Font);
    th := cv.TextHeight('0');

    // 目盛り文字の分だけ余白をとる
    FPlotRect := Rect(cv.TextWidth('24:00') + th, th,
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

      // 縦軸と横軸（実線）
      cv.Pen.Style := psSolid;
      cv.Pen.Color := clBlack;
      cv.MoveTo(FPlotRect.Left, FPlotRect.Top);
      cv.LineTo(FPlotRect.Left, FPlotRect.Bottom);
      cv.LineTo(FPlotRect.Right, FPlotRect.Bottom);
    end;

    Image1.Picture.Assign(bmp);
  finally
    bmp.Free;
  end;
end;

end.
