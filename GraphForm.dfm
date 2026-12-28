object Form3: TForm3
  Left = 0
  Top = 0
  Caption = #26085#12398#20986#26085#12398#20837#12426#12464#12521#12501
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
    Top = 201
    Width = 1074
    Height = 531
    Align = alClient
    OnMouseLeave = Image1MouseLeave
    OnMouseMove = Image1MouseMove
    ExplicitTop = 184
    ExplicitHeight = 548
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1074
    Height = 201
    Align = alTop
    TabOrder = 0
    DesignSize = (
      1074
      201)
    object Label2: TLabel
      Left = 612
      Top = 25
      Width = 139
      Height = 25
      Caption = #32076#24230' : Longitude'
    end
    object Label3: TLabel
      Left = 251
      Top = 25
      Width = 122
      Height = 25
      Caption = #32239#24230' : Latitude'
    end
    object EditLongitude: TEdit
      Left = 779
      Top = 21
      Width = 159
      Height = 33
      Alignment = taRightJustify
      TabOrder = 0
      Text = '139.6401091'
    end
    object EditLatitude: TEdit
      Left = 394
      Top = 21
      Width = 162
      Height = 33
      Alignment = taRightJustify
      TabOrder = 1
      Text = '35.7362716'
    end
    object SpinEditYear: TSpinEdit
      Left = 128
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
      OnChange = SpinEditYearChange
    end
    object ButtonUpdate: TButton
      Left = 24
      Top = 22
      Width = 75
      Height = 32
      Caption = #26356#26032
      TabOrder = 3
      OnClick = ButtonUpdateClick
    end
    object GroupBoxMini: TGroupBox
      Left = 24
      Top = 78
      Width = 441
      Height = 116
      Caption = #26368#23567#20516
      TabOrder = 4
      object LabeledEditSunRiseMin: TLabeledEdit
        Left = 16
        Top = 61
        Width = 121
        Height = 33
        EditLabel.Width = 56
        EditLabel.Height = 25
        EditLabel.Caption = #26085#12398#20986
        TabOrder = 0
        Text = ''
      end
      object LabeledEditSunsetMin: TLabeledEdit
        Left = 159
        Top = 64
        Width = 121
        Height = 33
        EditLabel.Width = 69
        EditLabel.Height = 25
        EditLabel.Caption = #26085#12398#20837#12426
        TabOrder = 1
        Text = ''
      end
      object LabeledEdit5: TLabeledEdit
        Left = 303
        Top = 64
        Width = 121
        Height = 33
        EditLabel.Width = 80
        EditLabel.Height = 25
        EditLabel.Caption = #26172#38291#26178#38291
        TabOrder = 2
        Text = ''
      end
    end
    object GroupBox1: TGroupBox
      Left = 512
      Top = 78
      Width = 497
      Height = 116
      Caption = #26368#22823#20516
      TabOrder = 5
      object LabeledEdit1: TLabeledEdit
        Left = 32
        Top = 74
        Width = 121
        Height = 33
        EditLabel.Width = 56
        EditLabel.Height = 25
        EditLabel.Caption = #26085#12398#20986
        TabOrder = 0
        Text = ''
      end
      object LabeledEdit2: TLabeledEdit
        Left = 188
        Top = 74
        Width = 121
        Height = 33
        EditLabel.Width = 69
        EditLabel.Height = 25
        EditLabel.Caption = #26085#12398#20837#12426
        TabOrder = 1
        Text = ''
      end
      object LabeledEdit3: TLabeledEdit
        Left = 344
        Top = 74
        Width = 121
        Height = 33
        EditLabel.Width = 80
        EditLabel.Height = 25
        EditLabel.Caption = #26172#38291#26178#38291
        TabOrder = 2
        Text = ''
      end
    end
  end
end
