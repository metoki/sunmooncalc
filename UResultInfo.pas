unit UResultInfo;

interface

type TResultInfo = class
    private
      FDate:TDate;
      FTime:TTime;
      FLatitude:double;     // 観測点 緯度
      FLongitude:double;    // 観測点 経度
    public
      property LocalDate:TDate read FDate write FDate;
      property Time:tTime read FTime write FTime ;
      property  Latitude:double read FLatitude write FLatitude;
      property  Longitude:double read FLongitude write FLongitude;


  end;

  type TSunInfo = class(TResultInfo)
    private
      FSunrise:TTime;
      FSuntransit:TTime; // 南中
      FSunset:TTime;
      FSuntransitAngle:double;

    public
      property  Sunrise : TTime read FSunrise write FSunrise;
      property  Suntransit : TTime read FSuntransit write FSuntransit;
      property  Sunset : TTime read FSunset write FSunset;
      property  SuntransitAngle : double read FSuntransitAngle write FSuntransitAngle;
      //南中高度 %.2f°  赤緯 %.4f°  均時差 %.2f分'

  end;

  type TMoonInfo = class(TResultInfo)
    private
      FMoonrise:TTime;
      FMoontransit:TTime; // 南中
      FMoonset:TTime;
      FMoontransitAngle:double;
      FMoonage:double;

    public
      property  Moonrise : TTime read FMoonrise write FMoonrise;
      property  Moonransit : TTime read FMoontransit write FMoontransit;
      property  Moonset : TTime read FMoonset write FMoonset;
      property  MoontransitAngle : double read FMoontransitAngle write FMoontransitAngle;
       //南中高度 %.2f°  赤緯 %.4f°  均時差 %.2f分'

  end;
implementation

end.
