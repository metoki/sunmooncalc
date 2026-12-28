unit CalcForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Mask,UConvert,UConsts,
  Vcl.ComCtrls, Vcl.Grids, Vcl.Samples.Calendar, Vcl.WinXCalendars;

type
  TForm2 = class(TForm)
    Label7: TLabel;
    Label8: TLabel;
    MaskEditUTCTime: TMaskEdit;
    MaskEditJPTime: TMaskEdit;
    Label12: TLabel;
    EditHour: TEdit;
    Label4: TLabel;
    EditMinutes: TEdit;
    Label5: TLabel;
    EditSecond: TEdit;
    Label6: TLabel;
    Label14: TLabel;
    EditDegreeAlpha: TEdit;
    GroupBox3: TGroupBox;
    EditAlphaRad: TEdit;
    EditDeltaRad: TEdit;
    Label13: TLabel;
    EditDeg: TEdit;
    Label9: TLabel;
    EditMinu: TEdit;
    Label10: TLabel;
    EditSec: TEdit;
    Label11: TLabel;
    EditDegreeDelta: TEdit;
    Label15: TLabel;
    EditDeclination: TEdit;
    Button1: TButton;
    CalendarPicker1: TCalendarPicker;
    Calendar1: TCalendar;
    MonthCalendar1: TMonthCalendar;
    procedure Button1Click(Sender: TObject);
  private
    { Private 宣言 }
  public
    { Public 宣言 }
  end;

var
  Form2: TForm2;

implementation

{$R *.dfm}

procedure TForm2.Button1Click(Sender: TObject);
var
  s:string;
  dg:double;
  d:TAngle;
begin
s := format('%sh%sm%ss',[EditHour.Text,EditMinutes.Text,EditSecond.Text]);

  d	 := TConvert.RightAscensionToDegree(s);
  EditDegreeAlpha.Text := format('%3.6f',[d.Degree]);
  dg := StrToFloat(EditDeg.Text) +
        (StrToFloat(EditMinu.Text) / 60) + (StrToFloat(EditSec.Text) / 3600);

  EditDegreeDelta.Text := format('%3.6f',[dg]);
  EditAlphaRad.Text := Format('%3.6f',[d.Degree * RAD]);
  EditDeltaRad.Text := Format('%3.6f',[dg * RAD]);
end;

end.
