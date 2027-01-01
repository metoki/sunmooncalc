unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Winapi.WebView2, Winapi.ActiveX,
  Vcl.Edge, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Menus, Vcl.StdActns, System.Actions,
  Vcl.ActnList, Vcl.WinXCalendars, Vcl.Grids, Vcl.Samples.Calendar, Vcl.Mask,
  Vcl.ExtCtrls, Vcl.Buttons, Vcl.Samples.Spin,System.Net.URLClient;

  type // マッププロバイダー
    TMapProvider = (mpGoogle,mpBing);

  type
    TLocation = record
      Latitude : double;    // 緯度
      Longitude : double;  // 経度
  end;

  type
     TMapUrl = record
     Provider : TMapProvider;
     Url : string;
  end;



type
  TForm1 = class(TForm)
    EdgeBrowser1: TEdgeBrowser;
    MainMenu1: TMainMenu;
    F1: TMenuItem;
    N1: TMenuItem;
    X1: TMenuItem;
    StatusBar1: TStatusBar;
    ActionList1: TActionList;
    Action1: TAction;
    FileExit1: TFileExit;
    GroupBox1: TGroupBox;
    CalendarView1: TCalendarView;
    Label2: TLabel;
    Label3: TLabel;
    EditLongitude: TEdit;
    EditLatitude: TEdit;
    ButtonSunRiseSet: TButton;
    LabelSunrise: TLabel;
    EditSunrise: TEdit;
    LabelTransit: TLabel;
    EditTransit: TEdit;
    LabelSunset: TLabel;
    EditSunset: TEdit;
    hyouji1: TMenuItem;
    N2: TMenuItem;
    SpeedButton1: TSpeedButton;
    RadioGroup1: TRadioGroup;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    EditSuninfo: TEdit;
    MenuGraph: TMenuItem;
    LabelMoonrise: TLabel;
    EditMoonrise: TEdit;
    LabelMoonset: TLabel;
    EditMoonset: TEdit;
    LabelMoonAge: TLabel;
    EditMoonAge: TEdit;
    MenuSphere: TMenuItem;
    MemoSunMoonInfo: TMemo;

    procedure ButtonSunRiseSetClick(Sender: TObject);
    procedure X1Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure EdgeBrowser1SourceChanged(Sender: TCustomEdgeBrowser;
      IsNewDocument: Boolean);
    procedure CalendarView1DrawDayOfWeek(Sender: TObject;
      DrawParams: TDrawParams; DayNumber: Integer; var Text: string);
    procedure CalendarView1DrawDayItem(Sender: TObject;
      DrawParams: TDrawViewInfoParams; CalendarViewViewInfo: TCellItemViewInfo);
    procedure N2Click(Sender: TObject);
    procedure RadioButton1Click(Sender: TObject);
    procedure RadioButton2Click(Sender: TObject);
    procedure MenuGraphClick(Sender: TObject);
    procedure MenuSphereClick(Sender: TObject);
  private
    { Private 宣言 }
    FMapUrl:TMapUrl;
    procedure SetMapUrl(mapUrl:TMapUrl);
    property  MapUrl:TMapUrl read FMapUrl write SetMapUrl;
    function ExtractLocationFromUrl(url:String;map:TMapProvider):TLocation;
    procedure ShowMoonRiseSet(Lat, Lon: Double);

  public
    { Public 宣言 }
  end;



var
  Form1: TForm1;

implementation
 uses UConvert,UConsts,USunRiseSet,UMoonRiseSet,CalcForm, GraphForm, SphereForm;
{$R *.dfm}


procedure TForm1.SetMapUrl(mapUrl : TMapUrl);
begin
   FMapUrl := mapUrl;
   if FMapUrl.Provider = TMapProvider.mpGoogle then
    StatusBar1.Panels[0].Text := 'Google'
   else
    StatusBar1.Panels[0].Text := 'Bing';

   StatusBar1.Panels[1].Text := FMapUrl.Url;
end;
//  URLから緯度と経度を取り出す
function TForm1.ExtractLocationFromUrl(url:String;map:TMapProvider):TLocation;
var
  location:TLocation;
  lat,log,s:string;
  idx:integer;
  pAt, pComma1,pComma2: Integer;
  v: Double;
  uri:TUri;
begin
  uri.Create(url);
  if map=TMapProvider.mpGoogle then
  begin
    pAt := Pos('@', url); // URLの「@」 の位置
    if pAt = 0 then
      Exit;
    pComma1 := Pos(',', url, pAt + 1); // 「,」 の位置
    if pComma1 = 0 then
      Exit;

    s := Copy(url, pAt + 1, pComma1 - pAt - 1); // 「@」 から「,」 までの位置
    // 数値として正しい場合のみ設定（小数点は常に '.'）
    if TryStrToFloat(s, v, TFormatSettings.Invariant) then
      location.Latitude := v;  //緯度

    pComma2 := Pos(',', url, pComma1 + 1); // URLの「@」 の位置
    s := Copy(url, pComma1 + 1, pComma2 - pComma1 - 1); // 「,」 から「,」 までの位置

    if TryStrToFloat(s, v, TFormatSettings.Invariant) then
      location.Longitude := v;   // 経度
  end;
  if map=TMapProvider.mpBing then
  begin
      s := uri.ParameterByName['cp'];
      pAt := Pos('%',s);
      lat := Copy(s,0,pAt-1);
      if TryStrToFloat(lat, v, TFormatSettings.Invariant) then
        location.Latitude := v;  //緯度

      log := Copy(s, pAt+3,s.Length);
      if TryStrToFloat(log, v, TFormatSettings.Invariant) then
        location.Longitude := v;   // 経度
  end;

   result := location;
end;

procedure TForm1.FormCreate(Sender: TObject);
var MapProvider:TMapProvider;
    Map : TMapUrl;
begin
  // 起動時にカレンダーの選択日付を本日にする（表示月も本日の月になる）
  CalendarView1.Date := Date;
  MapProvider := TMapProvider.mpGoogle;
  Map.Provider := MapProvider;
  Map.Url := GOOGLE_MAP;
  EdgeBrowser1.Navigate(Map.Url);
  CalendarView1.HeaderInfo.DaysOfWeekFont.Size := 14;
  CalendarView1.HeaderInfo.Font.Size := 14;

  MapURL := Map;


end;

procedure TForm1.N2Click(Sender: TObject);

begin
  Form2.Show;

end;

// 観測地点から見た天球を表示
procedure TForm1.MenuSphereClick(Sender: TObject);
begin
  Form4.SetObservation(CalendarView1.Date,
    StrToFloatDef(EditLatitude.Text, BASE_LATITUDE),
    StrToFloatDef(EditLongitude.Text, BASE_LONGITUDE));
  Form4.Show;
end;

// グラフフォームを表示
procedure TForm1.MenuGraphClick(Sender: TObject);
begin
  // 経度と緯度をグラフに渡す（SetTargetDate の描画で使うので先に設定する）
  Form3.EditLongitude.Text := EditLongitude.Text;
  Form3.EditLatitude.Text := EditLatitude.Text;
  // カレンダーで選択中の日付の年を渡し、グラフを描画する
  Form3.SetTargetDate(CalendarView1.Date);
  Form3.Show;
end;

procedure TForm1.RadioButton1Click(Sender: TObject);
var map : TMapUrl;
begin
  map.Provider := TMapProvider.mpGoogle;
  map.Url := GOOGLE_MAP;
  MapUrl := map;
  EdgeBrowser1.Navigate(MapUrl.Url);

end;

procedure TForm1.RadioButton2Click(Sender: TObject);
var map : TMapUrl;
begin
  map.Provider := TMapProvider.mpBing;
  map.Url := BING_MAP;
  MapUrl := map;
  EdgeBrowser1.Navigate(MapUrl.Url);
end;

// ブラウザの URL が変化したら、URL 中の「@緯度,経度,」から緯度を取り出す
// 例: https://www.google.com/maps/@35.7284318,139.6305656,5z?entry=ttu
procedure TForm1.EdgeBrowser1SourceChanged(Sender: TCustomEdgeBrowser;
  IsNewDocument: Boolean);
var
  loc:TLocation;
  map:TMapUrl;
begin
  loc := ExtractLocationFromUrl(Sender.LocationURL,MapUrl.Provider);
  EditLatitude.Text := loc.Latitude.ToString;
  EditLongitude.Text := loc.Longitude.ToString;
  map.Url := Sender.LocationURL;
  map.Provider := MapUrl.Provider;
  MapUrl := map;


end;

// 日付セルの描画：土曜は青、日曜は赤
procedure TForm1.CalendarView1DrawDayItem(Sender: TObject;
  DrawParams: TDrawViewInfoParams; CalendarViewViewInfo: TCellItemViewInfo);
var
  dow: Integer;
begin
  // 今日のセル（青背景＋白文字）はそのまま
  if vpToday in DrawParams.ViewInfoProperties then
    Exit;

  dow := DayOfWeek(CalendarViewViewInfo.Date); // 1:日曜 ... 7:土曜
  if vpCurrent in DrawParams.ViewInfoProperties then
  begin
    // 表示中の月の日付
    case dow of
      1: DrawParams.ForegroundColor := clRed;
      7: DrawParams.ForegroundColor := clBlue;
    end;
  end
  else
  begin
    // 前後の月の日付は淡い色
    case dow of
      1: DrawParams.ForegroundColor := $008080FF; // 淡い赤
      7: DrawParams.ForegroundColor := $00FFA080; // 淡い青
    end;
  end;
end;

// 曜日見出しの描画：土曜は青、日曜は赤、平日は黒
procedure TForm1.CalendarView1DrawDayOfWeek(Sender: TObject;
  DrawParams: TDrawParams; DayNumber: Integer; var Text: string);
var
  dow: TDaysOfWeek;
begin
  // DayNumber は列番号(0～6)。FirstDayOfWeek を加味して実際の曜日に変換
  dow := TDaysOfWeek((DayNumber + Ord(CalendarView1.FirstDayOfWeek)) mod 7);
  case dow of
    TDaysOfWeek.dwSunday:   DrawParams.ForegroundColor := clRed;
    TDaysOfWeek.dwSaturday: DrawParams.ForegroundColor := clBlue;
  else
    DrawParams.ForegroundColor := clWindowText;
  end;
end;

procedure TForm1.ButtonSunRiseSetClick(Sender: TObject);
var
  lat, lon: Double;
  r: TSunRiseSetResult;
begin
  lat := StrToFloatDef(EditLatitude.Text, BASE_LATITUDE);
  lon := StrToFloatDef(EditLongitude.Text, BASE_LONGITUDE);

  // 日本標準時(UTC+9)で計算
  r := TSunRiseSet.Calc(CalendarView1.Date, lat, lon, 9.0);
  MemoSunMoonInfo.Lines.Add(Format('%s',
    [FormatDateTime(DATE_FORMAT, CalendarView1.Date)]));
  MemoSunMoonInfo.Lines.Add(FormatDateTime('南中 hh:nn:ss', r.Transit));
  case r.Kind of
    seNormal:
      begin
        MemoSunMoonInfo.Lines.Add(FormatDateTime('日の出 hh:nn:ss', r.Sunrise));
        MemoSunMoonInfo.Lines.Add(FormatDateTime('日の入りhh:nn:ss', r.Sunset));
      end;
    sePolarDay:
      begin
        MemoSunMoonInfo.Lines.Add('白夜');
        MemoSunMoonInfo.Lines.Add('白夜');
      end;
    sePolarNight:
      begin
        MemoSunMoonInfo.Lines.Add('極夜');
        MemoSunMoonInfo.Lines.Add('極夜');
      end;
  end;


  EditSuninfo.Text := Format('南中高度 %.2f°  赤緯 %.4f°  均時差 %.2f分',
    [r.TransitAltitude, r.Declination, r.EquationOfTime]);

  ShowMoonRiseSet(lat, lon);
end;

// カレンダーで選択中の日付の月の出・月の入り・月齢を表示する
procedure TForm1.ShowMoonRiseSet(Lat, Lon: Double);
var
  r: TMoonRiseSetResult;
  noEvent: string;
begin
  // 日本標準時(UTC+9)で計算
  r := TMoonRiseSet.Calc(CalendarView1.Date, Lat, Lon, 9.0);

  // 月の出・月の入りの片方だけがない日は珍しくない。両方ないのは高緯度だけ
  if r.HasRise or r.HasSet then
    noEvent := 'なし'
  else if r.AboveAtStart then
    noEvent := '沈まない'
  else
    noEvent := '昇らない';

  if r.HasRise then
    EditMoonrise.Text := FormatDateTime('hh:nn:ss', r.Moonrise)
  else
    EditMoonrise.Text := noEvent;

  if r.HasSet then
    EditMoonset.Text := FormatDateTime('hh:nn:ss', r.Moonset)
  else
    EditMoonset.Text := noEvent;

  // 月齢と輝面比（光って見える割合）は正午の値
  EditMoonAge.Text := Format('%.1f（%.0f%%）',
    [TMoonRiseSet.Age(CalendarView1.Date, 9.0),
     TMoonRiseSet.IlluminatedFraction(CalendarView1.Date, 9.0) * 100]);
end;

procedure TForm1.SpeedButton1Click(Sender: TObject);
var loc:TLocation;
begin
  loc := ExtractLocationFromUrl(EdgeBrowser1.LocationURL,MapUrl.Provider);
  EditLongitude.Text := loc.Longitude.ToString;
  EditLatitude.Text := loc.Latitude.ToString;
  StatusBar1.Panels[0].Text := EdgeBrowser1.LocationURL;

end;

procedure TForm1.X1Click(Sender: TObject);
begin
  Close;
end;

end.
