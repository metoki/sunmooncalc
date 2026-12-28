object Form3: TForm3
  Left = 0
  Top = 0
  Caption = 'Form3'
  ClientHeight = 732
  ClientWidth = 1074
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -19
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 25
  object Image1: TImage
    Left = 0
    Top = 97
    Width = 1074
    Height = 635
    Align = alClient
    ExplicitTop = 184
    ExplicitHeight = 548
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1074
    Height = 97
    Align = alTop
    TabOrder = 0
    DesignSize = (
      1074
      97)
    object Label2: TLabel
      Left = 660
      Top = 29
      Width = 139
      Height = 25
      Caption = #32076#24230' : Longitude'
    end
    object Label3: TLabel
      Left = 283
      Top = 29
      Width = 122
      Height = 25
      Caption = #32239#24230' : Latitude'
    end
    object EditLongitude: TEdit
      Left = 811
      Top = 25
      Width = 159
      Height = 33
      Alignment = taRightJustify
      TabOrder = 0
      Text = '139.6401091'
    end
    object EditLatitude: TEdit
      Left = 426
      Top = 25
      Width = 162
      Height = 33
      Alignment = taRightJustify
      TabOrder = 1
      Text = '35.7362716'
    end
    object SpinEditYear: TSpinEdit
      Left = 80
      Top = 25
      Width = 81
      Height = 36
      Anchors = [akRight]
      AutoSelect = False
      MaxLength = 4
      MaxValue = 2030
      MinValue = 2026
      TabOrder = 2
      Value = 2026
    end
  end
end
