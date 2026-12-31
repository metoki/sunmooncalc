unit USunRiseSet;

{*
  日の出・日の入り・南中時刻の計算

  NOAA Solar Calculator / Jean Meeus "Astronomical Algorithms" に基づく簡易式。
  精度はおおむね ±1 分程度（大気差・視半径を含めた標準高度 -0.833° を使用）。

  - 太陽の赤緯 δ と均時差 E を求める
  - 南中時刻(UTC,分) = 720 - 4*経度 - E
  - 時角 H : cos H = (sin h0 - sin φ sin δ) / (cos φ cos δ)
  - 日の出 = 南中 - 4H, 日の入り = 南中 + 4H  (H は度)
  - 求めた時刻で δ, E を再計算して反復し精度を上げる
*}

interface

uses
  System.SysUtils, System.Math, System.DateUtils;

type
  TSunEventKind = (seNormal,       // 通常（日の出・日の入りあり）
                   sePolarDay,     // 白夜（一日中沈まない）
                   sePolarNight);  // 極夜（一日中昇らない）

  TSunRiseSetResult = record
    Kind: TSunEventKind;
    Sunrise: TDateTime;   // 地方時（TimeZone で指定した時差を適用）
    Transit: TDateTime;   // 南中時刻
    Sunset: TDateTime;
    TransitAltitude: Double; // 南中高度 [度]
    Declination: Double;     // 南中時の太陽赤緯 [度]
    EquationOfTime: Double;  // 南中時の均時差 [分]
  end;

  TSunRiseSet = class
  private
    class procedure SolarParams(JD: Double; out Decl, EqTime: Double); static;
    class function HourAngle(Lat, Decl, Altitude: Double; out HA: Double): Integer; static;
  public
    const
      SUN_ALTITUDE = -0.833; // 日の出・日の入り時の太陽中心高度（大気差 34' + 視半径 16'）

    /// <summary>
    ///  ADate の日の出・日の入りを計算する。
    ///  Latitude: 北緯を正, Longitude: 東経を正, TimeZone: UTC からの時差[時間]（日本は 9）
    /// </summary>
    class function Calc(ADate: TDateTime; Latitude, Longitude: Double;
      TimeZone: Double = 9.0): TSunRiseSetResult; static;

    /// <summary>
    ///  地方時 ATime の太陽の中心の方位（北 0°、東回り）と高度[度]。大気差は含まない
    /// </summary>
    class procedure Horizontal(ATime: TDateTime; Latitude, Longitude, TimeZone: Double;
      out Azimuth, Altitude: Double); static;
  end;

implementation

{ TSunRiseSet }

// ユリウス日 JD における太陽の赤緯[度]と均時差[分]
class procedure TSunRiseSet.SolarParams(JD: Double; out Decl, EqTime: Double);
var
  T, L0, M, e, C, TrueLong, Omega, Lambda, Eps0, Eps, y: Double;
  L0r, Mr: Double;
begin
  T := (JD - 2451545.0) / 36525.0;   // J2000.0 からのユリウス世紀

  // 太陽の平均黄経
  L0 := FMod(280.46646 + T * (36000.76983 + T * 0.0003032), 360.0);
  if L0 < 0 then L0 := L0 + 360.0;
  // 太陽の平均近点角
  M := 357.52911 + T * (35999.05029 - 0.0001537 * T);
  // 地球軌道の離心率
  e := 0.016708634 - T * (0.000042037 + 0.0000001267 * T);

  Mr := DegToRad(M);
  // 中心差
  C := Sin(Mr) * (1.914602 - T * (0.004817 + 0.000014 * T))
     + Sin(2 * Mr) * (0.019993 - 0.000101 * T)
     + Sin(3 * Mr) * 0.000289;

  TrueLong := L0 + C;
  Omega := 125.04 - 1934.136 * T;
  // 視黄経
  Lambda := TrueLong - 0.00569 - 0.00478 * Sin(DegToRad(Omega));

  // 黄道傾斜角
  Eps0 := 23.0 + (26.0 + (21.448 - T * (46.815 + T * (0.00059 - T * 0.001813))) / 60.0) / 60.0;
  Eps := Eps0 + 0.00256 * Cos(DegToRad(Omega));

  // 赤緯
  Decl := RadToDeg(ArcSin(Sin(DegToRad(Eps)) * Sin(DegToRad(Lambda))));

  // 均時差[分]
  y := Sqr(Tan(DegToRad(Eps) / 2));
  L0r := DegToRad(L0);
  EqTime := 4.0 * RadToDeg(
      y * Sin(2 * L0r)
    - 2 * e * Sin(Mr)
    + 4 * e * y * Sin(Mr) * Cos(2 * L0r)
    - 0.5 * y * y * Sin(4 * L0r)
    - 1.25 * e * e * Sin(2 * Mr));
end;

// 時角[度]を求める。戻り値 0:正常 1:白夜 -1:極夜
class function TSunRiseSet.HourAngle(Lat, Decl, Altitude: Double; out HA: Double): Integer;
var
  LatR, DeclR, CosH: Double;
begin
  LatR := DegToRad(Lat);
  DeclR := DegToRad(Decl);
  CosH := (Sin(DegToRad(Altitude)) - Sin(LatR) * Sin(DeclR)) / (Cos(LatR) * Cos(DeclR));
  if CosH < -1 then
  begin
    HA := 180;
    Result := 1;      // 常に地平線上
  end
  else if CosH > 1 then
  begin
    HA := 0;
    Result := -1;     // 常に地平線下
  end
  else
  begin
    HA := RadToDeg(ArcCos(CosH));
    Result := 0;
  end;
end;

class procedure TSunRiseSet.Horizontal(ATime: TDateTime;
  Latitude, Longitude, TimeZone: Double; out Azimuth, Altitude: Double);
var
  UtcTime: TDateTime;
  Decl, EqT, HA: Double;
begin
  UtcTime := ATime - TimeZone / HoursPerDay;
  SolarParams(DateTimeToJulianDate(UtcTime), Decl, EqT);

  // 時角（南中を 0 とし、西へ向かって正）。360°の差は三角関数に影響しない
  HA := DegToRad((Frac(UtcTime) * MinsPerDay + 4.0 * Longitude + EqT - 720.0) / 4.0);
  Decl := DegToRad(Decl);
  Latitude := DegToRad(Latitude);
  Altitude := RadToDeg(ArcSin(EnsureRange(Sin(Latitude) * Sin(Decl)
    + Cos(Latitude) * Cos(Decl) * Cos(HA), -1.0, 1.0)));
  Azimuth := RadToDeg(ArcTan2(-Cos(Decl) * Sin(HA),
    Sin(Decl) * Cos(Latitude) - Cos(Decl) * Cos(HA) * Sin(Latitude)));
  if Azimuth < 0 then
    Azimuth := Azimuth + 360.0;
end;

class function TSunRiseSet.Calc(ADate: TDateTime; Latitude, Longitude: Double;
  TimeZone: Double): TSunRiseSetResult;
const
  ITERATIONS = 3;
var
  JD0, Decl, EqT, HA, NoonMin, RiseMin, SetMin: Double;
  i, st: Integer;
  Day: TDateTime;

  // UTC の分 → 地方時 TDateTime
  function ToLocal(UtcMin: Double): TDateTime;
  begin
    Result := Day + (UtcMin + TimeZone * 60.0) / MinsPerDay;
  end;

begin
  Day := DateOf(ADate);
  // 地方時の 0 時に対応する UT 0h のユリウス日
  JD0 := DateTimeToJulianDate(Day);

  // --- 南中時刻 ---
  // 地方時の正午付近（UTC 分）を初期値として反復
  NoonMin := 720.0 - TimeZone * 60.0;
  for i := 1 to ITERATIONS do
  begin
    SolarParams(JD0 + NoonMin / MinsPerDay, Decl, EqT);
    NoonMin := 720.0 - 4.0 * Longitude - EqT;
  end;
  SolarParams(JD0 + NoonMin / MinsPerDay, Decl, EqT);

  Result.Transit := ToLocal(NoonMin);
  Result.Declination := Decl;
  Result.EquationOfTime := EqT;
  Result.TransitAltitude := 90.0 - Abs(Latitude - Decl);

  st := HourAngle(Latitude, Decl, SUN_ALTITUDE, HA);
  case st of
    1:  Result.Kind := sePolarDay;
    -1: Result.Kind := sePolarNight;
  else
    Result.Kind := seNormal;
  end;
  if Result.Kind <> seNormal then
  begin
    Result.Sunrise := 0;
    Result.Sunset := 0;
    Exit;
  end;

  // --- 日の出 ---
  RiseMin := NoonMin - 4.0 * HA;
  for i := 1 to ITERATIONS do
  begin
    SolarParams(JD0 + RiseMin / MinsPerDay, Decl, EqT);
    if HourAngle(Latitude, Decl, SUN_ALTITUDE, HA) <> 0 then Break;
    RiseMin := 720.0 - 4.0 * Longitude - EqT - 4.0 * HA;
  end;

  // --- 日の入り ---
  SolarParams(JD0 + NoonMin / MinsPerDay, Decl, EqT);
  HourAngle(Latitude, Decl, SUN_ALTITUDE, HA);
  SetMin := NoonMin + 4.0 * HA;
  for i := 1 to ITERATIONS do
  begin
    SolarParams(JD0 + SetMin / MinsPerDay, Decl, EqT);
    if HourAngle(Latitude, Decl, SUN_ALTITUDE, HA) <> 0 then Break;
    SetMin := 720.0 - 4.0 * Longitude - EqT + 4.0 * HA;
  end;

  Result.Sunrise := ToLocal(RiseMin);
  Result.Sunset := ToLocal(SetMin);
end;

end.
