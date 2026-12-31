object Form4: TForm4
  Left = 0
  Top = 0
  Caption = #22825#29699
  ClientHeight = 759
  ClientWidth = 1020
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1020
    Height = 97
    Align = alTop
    TabOrder = 0
    ExplicitWidth = 1014
    object LabelLocation: TLabel
      Left = 24
      Top = 14
      Width = 52
      Height = 15
      Caption = #35251#28204#22320#28857
    end
    object LabelSun: TLabel
      Left = 24
      Top = 40
      Width = 26
      Height = 15
      Caption = #22826#38525
    end
    object LabelMoon: TLabel
      Left = 24
      Top = 66
      Width = 13
      Height = 15
      Caption = #26376
    end
    object ButtonResetView: TButton
      Left = 560
      Top = 32
      Width = 145
      Height = 33
      Caption = #21021#26399#12398#21521#12365#12395#25147#12377
      TabOrder = 0
      OnClick = ButtonResetViewClick
    end
  end
  object Panel2: TPanel
    Left = 0
    Top = 97
    Width = 1020
    Height = 643
    Align = alClient
    TabOrder = 1
    OnResize = Panel2Resize
    ExplicitWidth = 1014
    ExplicitHeight = 626
    object Image1: TImage
      Left = 1
      Top = 1
      Width = 1018
      Height = 641
      Align = alClient
      OnMouseDown = Image1MouseDown
      OnMouseMove = Image1MouseMove
      OnMouseUp = Image1MouseUp
      ExplicitLeft = 584
      ExplicitTop = 200
      ExplicitWidth = 105
      ExplicitHeight = 105
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 740
    Width = 1020
    Height = 19
    Panels = <>
    SimplePanel = True
    ExplicitTop = 723
    ExplicitWidth = 1014
  end
end
