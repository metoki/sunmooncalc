object Form1: TForm1
  Left = 0
  Top = 0
  Action = FileExit1
  Caption = #26085#12398#20986#26085#12398#20837#12426#35336#31639
  ClientHeight = 923
  ClientWidth = 1067
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -19
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu1
  OnCreate = FormCreate
  TextHeight = 25
  object EdgeBrowser1: TEdgeBrowser
    Left = 0
    Top = 385
    Width = 1067
    Height = 508
    Align = alClient
    TabOrder = 0
    AllowSingleSignOnUsingOSPrimaryAccount = False
    TargetCompatibleBrowserVersion = '117.0.2045.28'
    UserDataFolder = '%LOCALAPPDATA%\bds.exe.WebView2'
    OnSourceChanged = EdgeBrowser1SourceChanged
    ExplicitWidth = 1061
    ExplicitHeight = 491
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 893
    Width = 1067
    Height = 30
    Panels = <
      item
        Alignment = taCenter
        Bevel = pbRaised
        Text = 'MapProvider'
        Width = 100
      end
      item
        Bevel = pbRaised
        Text = 'URL'
        Width = 400
      end>
    ExplicitTop = 876
    ExplicitWidth = 1061
  end
  object GroupBox1: TGroupBox
    Left = 0
    Top = 0
    Width = 1067
    Height = 385
    Align = alTop
    TabOrder = 2
    ExplicitWidth = 1061
    object Label2: TLabel
      Left = 627
      Top = 84
      Width = 139
      Height = 25
      Caption = #32076#24230' : Longitude'
    end
    object Label3: TLabel
      Left = 627
      Top = 130
      Width = 122
      Height = 25
      Caption = #32239#24230' : Latitude'
    end
    object LabelSunrise: TLabel
      Left = 331
      Top = 84
      Width = 56
      Height = 25
      Caption = #26085#12398#20986
    end
    object LabelTransit: TLabel
      Left = 351
      Top = 130
      Width = 40
      Height = 25
      Caption = #21335#20013
    end
    object LabelSunset: TLabel
      Left = 326
      Top = 184
      Width = 69
      Height = 25
      Caption = #26085#12398#20837#12426
    end
    object LabelSunInfo: TLabel
      Left = 571
      Top = 19
      Width = 47
      Height = 25
      Alignment = taCenter
      Caption = '- - - -'
    end
    object LabelMoonrise: TLabel
      Left = 700
      Top = 278
      Width = 56
      Height = 25
      Caption = #26376#12398#20986
    end
    object LabelMoonset: TLabel
      Left = 700
      Top = 314
      Width = 69
      Height = 25
      Caption = #26376#12398#20837#12426
    end
    object LabelMoonAge: TLabel
      Left = 700
      Top = 350
      Width = 40
      Height = 25
      Caption = #26376#40802
    end
    object SpeedButton1: TSpeedButton
      Left = 818
      Top = 24
      Width = 113
      Height = 33
      Caption = #24231#27161#35373#23450
      OnClick = SpeedButton1Click
    end
    object RadioGroup1: TRadioGroup
      Left = 336
      Top = 282
      Width = 297
      Height = 89
      Caption = 'Map'
      TabOrder = 7
    end
    object CalendarView1: TCalendarView
      Left = 16
      Top = 35
      Width = 297
      Height = 320
      Date = 45284.00000000000000000
      FirstDayOfWeek = dwMonday
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -24
      Font.Name = 'Segoe UI'
      Font.Style = []
      HeaderInfo.DaysOfWeekFont.Charset = DEFAULT_CHARSET
      HeaderInfo.DaysOfWeekFont.Color = clRed
      HeaderInfo.DaysOfWeekFont.Height = -1
      HeaderInfo.DaysOfWeekFont.Name = 'Segoe UI'
      HeaderInfo.DaysOfWeekFont.Style = []
      HeaderInfo.Font.Charset = DEFAULT_CHARSET
      HeaderInfo.Font.Color = clWindowText
      HeaderInfo.Font.Height = -1
      HeaderInfo.Font.Name = 'Segoe UI'
      HeaderInfo.Font.Style = []
      HeaderInfo.OnDrawDayOfWeek = CalendarView1DrawDayOfWeek
      OnDrawDayItem = CalendarView1DrawDayItem
      SelectionColor = clBlue
      TabOrder = 0
      TodayColor = clBlue
    end
    object EditLongitude: TEdit
      Left = 818
      Top = 84
      Width = 159
      Height = 33
      Alignment = taRightJustify
      TabOrder = 1
      Text = '139.6401091'
    end
    object EditLatitude: TEdit
      Left = 818
      Top = 130
      Width = 162
      Height = 33
      Alignment = taRightJustify
      TabOrder = 2
      Text = '35.7362716'
    end
    object ButtonSunRiseSet: TButton
      Left = 336
      Top = 14
      Width = 200
      Height = 43
      Caption = #26085#12392#26376#12398#20986#20837#12426
      TabOrder = 3
      OnClick = ButtonSunRiseSetClick
    end
    object EditSunrise: TEdit
      Left = 435
      Top = 80
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 4
    end
    object EditTransit: TEdit
      Left = 435
      Top = 130
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 5
    end
    object EditSunset: TEdit
      Left = 435
      Top = 180
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 6
    end
    object RadioButton1: TRadioButton
      Left = 360
      Top = 325
      Width = 113
      Height = 30
      Caption = 'Google'
      Checked = True
      Color = clHotLight
      ParentColor = False
      TabOrder = 8
      TabStop = True
      OnClick = RadioButton1Click
    end
    object RadioButton2: TRadioButton
      Left = 503
      Top = 325
      Width = 97
      Height = 30
      Caption = 'Bing'
      TabOrder = 9
      OnClick = RadioButton2Click
    end
    object EditSuninfo: TEdit
      Left = 331
      Top = 235
      Width = 657
      Height = 33
      Color = clCream
      ReadOnly = True
      TabOrder = 10
    end
    object EditMoonrise: TEdit
      Left = 818
      Top = 274
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 11
    end
    object EditMoonset: TEdit
      Left = 818
      Top = 310
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 12
    end
    object EditMoonAge: TEdit
      Left = 818
      Top = 346
      Width = 150
      Height = 33
      Alignment = taCenter
      ReadOnly = True
      TabOrder = 13
    end
  end
  object MainMenu1: TMainMenu
    Left = 48
    Top = 496
    object F1: TMenuItem
      Caption = #12501#12449#12452#12523'(&F)'
      object N1: TMenuItem
        Caption = '-'
      end
      object X1: TMenuItem
        Action = FileExit1
        OnClick = X1Click
      end
    end
    object hyouji1: TMenuItem
      Caption = #34920#31034'(&D)'
      object N2: TMenuItem
        Caption = #35336#31639#12501#12457#12540#12512
        OnClick = N2Click
      end
      object MenuGraph: TMenuItem
        Caption = #12464#12521#12501
        OnClick = MenuGraphClick
      end
      object MenuSphere: TMenuItem
        Caption = #22825#29699
        OnClick = MenuSphereClick
      end
    end
  end
  object ActionList1: TActionList
    Left = 264
    Top = 136
    object Action1: TAction
      Caption = 'Action1'
    end
    object FileExit1: TFileExit
      Category = #12501#12449#12452#12523
      Caption = #32066#20102'(&X)'
      Hint = #32066#20102'|'#12450#12503#12522#12465#12540#12471#12519#12531#12434#32066#20102#12375#12414#12377
      ImageIndex = 43
    end
  end
end
