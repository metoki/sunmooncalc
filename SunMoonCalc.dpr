program SunMoonCalc;

uses
  Vcl.Forms,
  Main in 'Main.pas' {Form1},
  UConsts in 'UConsts.pas',
  UConvert in 'UConvert.pas',
  USunRiseSet in 'USunRiseSet.pas',
  CalcForm in 'CalcForm.pas' {Form2},
  GraphForm in 'GraphForm.pas' {Form3},
  UMoonRiseSet in 'UMoonRiseSet.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TForm2, Form2);
  Application.CreateForm(TForm2, Form2);
  Application.CreateForm(TForm3, Form3);
  Application.Run;
end.
