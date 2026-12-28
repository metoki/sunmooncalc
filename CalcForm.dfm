object Form2: TForm2
  Left = 0
  Top = 0
  Caption = #35336#31639
  ClientHeight = 683
  ClientWidth = 1085
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -19
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 25
  object Label7: TLabel
    Left = 46
    Top = 35
    Width = 100
    Height = 25
    Caption = #19990#30028#27161#28310#26178
  end
  object Label8: TLabel
    Left = 46
    Top = 91
    Width = 100
    Height = 25
    Caption = #26085#26412#27161#28310#26178
  end
  object Label12: TLabel
    Left = 125
    Top = 137
    Width = 40
    Height = 25
    Caption = #36196#32076
  end
  object Label4: TLabel
    Left = 181
    Top = 178
    Width = 11
    Height = 25
    Caption = 'h'
  end
  object Label5: TLabel
    Left = 253
    Top = 178
    Width = 16
    Height = 25
    Caption = 'm'
  end
  object Label6: TLabel
    Left = 381
    Top = 178
    Width = 8
    Height = 25
    Caption = 's'
  end
  object Label14: TLabel
    Left = 717
    Top = 136
    Width = 12
    Height = 25
    Caption = #945
  end
  object Label13: TLabel
    Left = 125
    Top = 215
    Width = 40
    Height = 25
    Caption = #36196#32239
  end
  object Label9: TLabel
    Left = 181
    Top = 256
    Width = 7
    Height = 25
    Caption = #176
  end
  object Label10: TLabel
    Left = 253
    Top = 256
    Width = 4
    Height = 25
    Caption = #8242
  end
  object Label11: TLabel
    Left = 381
    Top = 256
    Width = 7
    Height = 25
    Caption = #8243
  end
  object Label15: TLabel
    Left = 718
    Top = 220
    Width = 11
    Height = 25
    Caption = #948
  end
  object MaskEditUTCTime: TMaskEdit
    Left = 201
    Top = 32
    Width = 206
    Height = 33
    Alignment = taCenter
    EditMask = '!9999/99/00 !90:00:00;1;_'
    MaxLength = 19
    TabOrder = 0
    Text = '    /  /     :  :  '
  end
  object MaskEditJPTime: TMaskEdit
    Left = 201
    Top = 91
    Width = 206
    Height = 33
    Alignment = taCenter
    EditMask = '!9999/99/00 !90:00:00;1;_'
    MaxLength = 19
    TabOrder = 1
    Text = '    /  /     :  :  '
  end
  object EditHour: TEdit
    Left = 128
    Top = 175
    Width = 43
    Height = 33
    Alignment = taRightJustify
    TabOrder = 2
    Text = '0'
  end
  object EditMinutes: TEdit
    Left = 201
    Top = 175
    Width = 46
    Height = 33
    Alignment = taRightJustify
    TabOrder = 3
    Text = '0'
  end
  object EditSecond: TEdit
    Left = 280
    Top = 175
    Width = 95
    Height = 33
    Alignment = taRightJustify
    TabOrder = 4
    Text = '0'
  end
  object EditDegreeAlpha: TEdit
    Left = 718
    Top = 174
    Width = 153
    Height = 33
    Alignment = taRightJustify
    TabOrder = 5
    Text = '0'
  end
  object GroupBox3: TGroupBox
    Left = 434
    Top = 137
    Width = 257
    Height = 169
    Caption = 'Radian'
    TabOrder = 6
    object EditAlphaRad: TEdit
      Left = 16
      Top = 40
      Width = 201
      Height = 33
      Alignment = taRightJustify
      TabOrder = 0
      Text = '0'
    end
    object EditDeltaRad: TEdit
      Left = 17
      Top = 110
      Width = 200
      Height = 33
      Alignment = taRightJustify
      TabOrder = 1
      Text = '0'
    end
  end
  object EditDeg: TEdit
    Left = 132
    Top = 253
    Width = 43
    Height = 33
    Alignment = taRightJustify
    TabOrder = 7
    Text = '0'
  end
  object EditMinu: TEdit
    Left = 201
    Top = 253
    Width = 46
    Height = 33
    Alignment = taRightJustify
    TabOrder = 8
    Text = '0'
  end
  object EditSec: TEdit
    Left = 280
    Top = 253
    Width = 95
    Height = 33
    Alignment = taRightJustify
    TabOrder = 9
    Text = '0'
  end
  object EditDegreeDelta: TEdit
    Left = 718
    Top = 252
    Width = 153
    Height = 33
    Alignment = taRightJustify
    TabOrder = 10
    Text = '0'
  end
  object EditDeclination: TEdit
    Left = 434
    Top = 331
    Width = 196
    Height = 33
    Alignment = taRightJustify
    TabOrder = 11
    Text = '23'#176' 30'#8242' 20'#8243
  end
  object Button1: TButton
    Left = 62
    Top = 325
    Width = 89
    Height = 36
    Caption = 'Debug'
    TabOrder = 12
    OnClick = Button1Click
  end
  object CalendarPicker1: TCalendarPicker
    Left = 52
    Top = 400
    Width = 229
    Height = 32
    CalendarHeaderInfo.DaysOfWeekFont.Charset = DEFAULT_CHARSET
    CalendarHeaderInfo.DaysOfWeekFont.Color = clWindowText
    CalendarHeaderInfo.DaysOfWeekFont.Height = -20
    CalendarHeaderInfo.DaysOfWeekFont.Name = 'Segoe UI'
    CalendarHeaderInfo.DaysOfWeekFont.Style = []
    CalendarHeaderInfo.Font.Charset = DEFAULT_CHARSET
    CalendarHeaderInfo.Font.Color = clWindowText
    CalendarHeaderInfo.Font.Height = -30
    CalendarHeaderInfo.Font.Name = 'Segoe UI'
    CalendarHeaderInfo.Font.Style = []
    Color = clWindow
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clGray
    Font.Height = -24
    Font.Name = 'Segoe UI'
    Font.Style = []
    TabOrder = 13
    TextHint = #26085#20184#12434#36984#25246#12375#12414#12377
  end
  object Calendar1: TCalendar
    Left = 331
    Top = 378
    Width = 320
    Height = 207
    StartOfWeek = 0
    TabOrder = 14
  end
  object MonthCalendar1: TMonthCalendar
    Left = 688
    Top = 344
    Width = 295
    Height = 250
    Date = 46383.000000000000000000
    TabOrder = 15
  end
end
