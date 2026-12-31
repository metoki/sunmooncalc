unit UMoonRiseSet;

{*
  月の出・月の入り時刻の計算

  月の位置は Jean Meeus "Astronomical Algorithms" 第47章の級数（主要項）で求める。
  月は1日に約13°動くため、太陽のような時角の式ではなく、
  地方時 0時～24時の高度を一定間隔で調べ、地平線を横切る時刻を二分法で求める。

  - 出入りの定義は国立天文台と同じく「月の中心」が地平線に一致する時刻
    （大気差 35'8" と地平視差を考慮。標高は 0m とする）
  - 月の出・月の入りは1日あたり約50分ずつ遅れるので、どちらかがない日がある
*}

interface

uses
  System.SysUtils, System.Math, System.DateUtils;

type
  TMoonRiseSetResult = record
    HasRise: Boolean;     // その日に月の出があるか
    HasSet: Boolean;      // その日に月の入りがあるか
    Moonrise: TDateTime;  // 地方時（TimeZone で指定した時差を適用）
    Moonset: TDateTime;
    AboveAtStart: Boolean; // 0時に月が地平線上にあるか
  end;

  TMoonRiseSet = class
  private
    class procedure GeocentricHorizontal(JD, Latitude, Longitude: Double;
      out Azimuth, Altitude, Parallax: Double); static;
    class function HeightAboveHorizon(JD, Latitude, Longitude: Double): Double; static;
    class function Elongation(JDE: Double): Double; static;
  public
    const
      REFRACTION = 35.0 / 60.0 + 8.0 / 3600.0; // 地平線での大気差 [度]

    /// <summary>
    ///  力学時のユリウス日 JDE における月の地心黄経・黄緯[度]と距離[km]
    ///  （その日の平均分点。章動は含まない）
    /// </summary>
    class procedure Position(JDE: Double; out Lambda, Beta, Distance: Double); static;

    /// <summary>
    ///  ADate の月の出・月の入りを計算する。
    ///  Latitude: 北緯を正, Longitude: 東経を正, TimeZone: UTC からの時差[時間]（日本は 9）
    /// </summary>
    class function Calc(ADate: TDateTime; Latitude, Longitude: Double;
      TimeZone: Double = 9.0): TMoonRiseSetResult; static;

    /// <summary>
    ///  ADate の地方時正午における月齢（直前の朔＝新月からの経過日数）
    /// </summary>
    class function Age(ADate: TDateTime; TimeZone: Double = 9.0): Double; static;

    /// <summary>
    ///  ADate の地方時正午における輝面比（月面のうち光って見える割合。0:新月 ～ 1:満月）
    /// </summary>
    class function IlluminatedFraction(ADate: TDateTime; TimeZone: Double = 9.0): Double; static;

    /// <summary>
    ///  地方時 ATime に観測地点から見た月の中心の方位（北 0°、東回り）と高度[度]。
    ///  地平視差を含み、大気差は含まない
    /// </summary>
    class procedure Horizontal(ATime: TDateTime; Latitude, Longitude, TimeZone: Double;
      out Azimuth, Altitude: Double); static;
  end;

implementation

type
  // 引数の係数 (D, M, M', F) と、黄経の振幅[1e-6度]・距離の振幅[1e-3km]
  TLonTerm = record
    D, M, Mp, F, SinL, CosR: Integer;
  end;
  // 引数の係数と、黄緯の振幅[1e-6度]
  TLatTerm = record
    D, M, Mp, F, SinB: Integer;
  end;

const
  LON_TERMS: array[0..31] of TLonTerm = (
    (D:0; M:0; Mp:1; F:0; SinL:6288774; CosR:-20905355),
    (D:2; M:0; Mp:-1; F:0; SinL:1274027; CosR:-3699111),
    (D:2; M:0; Mp:0; F:0; SinL:658314; CosR:-2955968),
    (D:0; M:0; Mp:2; F:0; SinL:213618; CosR:-569925),
    (D:0; M:1; Mp:0; F:0; SinL:-185116; CosR:48888),
    (D:0; M:0; Mp:0; F:2; SinL:-114332; CosR:-3149),
    (D:2; M:0; Mp:-2; F:0; SinL:58793; CosR:246158),
    (D:2; M:-1; Mp:-1; F:0; SinL:57066; CosR:-152138),
    (D:2; M:0; Mp:1; F:0; SinL:53322; CosR:-170733),
    (D:2; M:-1; Mp:0; F:0; SinL:45758; CosR:-204586),
    (D:0; M:1; Mp:-1; F:0; SinL:-40923; CosR:-129620),
    (D:1; M:0; Mp:0; F:0; SinL:-34720; CosR:108743),
    (D:0; M:1; Mp:1; F:0; SinL:-30383; CosR:104755),
    (D:2; M:0; Mp:0; F:-2; SinL:15327; CosR:10321),
    (D:0; M:0; Mp:1; F:2; SinL:-12528; CosR:0),
    (D:0; M:0; Mp:1; F:-2; SinL:10980; CosR:79661),
    (D:4; M:0; Mp:-1; F:0; SinL:10675; CosR:-34782),
    (D:0; M:0; Mp:3; F:0; SinL:10034; CosR:-23210),
    (D:4; M:0; Mp:-2; F:0; SinL:8548; CosR:-21636),
    (D:2; M:1; Mp:-1; F:0; SinL:-7888; CosR:24208),
    (D:2; M:1; Mp:0; F:0; SinL:-6766; CosR:30824),
    (D:1; M:0; Mp:-1; F:0; SinL:-5163; CosR:-8379),
    (D:1; M:1; Mp:0; F:0; SinL:4987; CosR:-16675),
    (D:2; M:-1; Mp:1; F:0; SinL:4036; CosR:-12831),
    (D:2; M:0; Mp:2; F:0; SinL:3994; CosR:-10445),
    (D:4; M:0; Mp:0; F:0; SinL:3861; CosR:-11650),
    (D:2; M:0; Mp:-3; F:0; SinL:3665; CosR:14403),
    (D:0; M:1; Mp:-2; F:0; SinL:-2689; CosR:-7003),
    (D:2; M:0; Mp:-1; F:2; SinL:-2602; CosR:0),
    (D:2; M:-1; Mp:-2; F:0; SinL:2390; CosR:10056),
    (D:1; M:0; Mp:1; F:0; SinL:-2348; CosR:6322),
    (D:2; M:-2; Mp:0; F:0; SinL:2236; CosR:-9884)
  );

  LAT_TERMS: array[0..26] of TLatTerm = (
    (D:0; M:0; Mp:0; F:1; SinB:5128122),
    (D:0; M:0; Mp:1; F:1; SinB:280602),
    (D:0; M:0; Mp:1; F:-1; SinB:277693),
    (D:2; M:0; Mp:0; F:-1; SinB:173237),
    (D:2; M:0; Mp:-1; F:1; SinB:55413),
    (D:2; M:0; Mp:-1; F:-1; SinB:46271),
    (D:2; M:0; Mp:0; F:1; SinB:32573),
    (D:0; M:0; Mp:2; F:1; SinB:17198),
    (D:2; M:0; Mp:1; F:-1; SinB:9266),
    (D:0; M:0; Mp:2; F:-1; SinB:8822),
    (D:2; M:-1; Mp:0; F:-1; SinB:8216),
    (D:2; M:0; Mp:-2; F:-1; SinB:4324),
    (D:2; M:0; Mp:1; F:1; SinB:4200),
    (D:2; M:1; Mp:0; F:-1; SinB:-3359),
    (D:2; M:-1; Mp:-1; F:1; SinB:2463),
    (D:2; M:-1; Mp:0; F:1; SinB:2211),
    (D:2; M:-1; Mp:-1; F:-1; SinB:2065),
    (D:0; M:1; Mp:-1; F:-1; SinB:-1870),
    (D:4; M:0; Mp:-1; F:-1; SinB:1828),
    (D:0; M:1; Mp:0; F:1; SinB:-1794),
    (D:0; M:0; Mp:0; F:3; SinB:-1749),
    (D:0; M:1; Mp:-1; F:1; SinB:-1565),
    (D:1; M:0; Mp:0; F:1; SinB:-1491),
    (D:0; M:1; Mp:1; F:1; SinB:-1475),
    (D:0; M:1; Mp:1; F:-1; SinB:-1410),
    (D:0; M:1; Mp:0; F:-1; SinB:-1344),
    (D:1; M:0; Mp:0; F:-1; SinB:-1335)
  );

{ TMoonRiseSet }

class procedure TMoonRiseSet.Position(JDE: Double; out Lambda, Beta, Distance: Double);
var
  T, Lp, D, M, Mp, F, E, A1, A2, A3, Arg, SumL, SumB, SumR: Double;
  LonTerm: TLonTerm;
  LatTerm: TLatTerm;

  // 太陽の平均近点角 M を含む項は、地球軌道の離心率の変化を補正する
  function Ecc(MCoef: Integer): Double;
  begin
    case Abs(MCoef) of
      1: Result := E;
      2: Result := E * E;
    else
      Result := 1;
    end;
  end;

  function Radians(Degrees: Double): Double;
  begin
    Result := DegToRad(FMod(Degrees, 360.0));
  end;

begin
  T := (JDE - 2451545.0) / 36525.0;   // J2000.0 からのユリウス世紀

  // 月の平均黄経、平均離角、太陽と月の平均近点角、月の緯度引数
  Lp := Radians(218.3164477 + T * (481267.88123421 - T * (0.0015786 - T / 538841.0)));
  D  := Radians(297.8501921 + T * (445267.1114034 - T * (0.0018819 - T / 545868.0)));
  M  := Radians(357.5291092 + T * (35999.0502909 - T * 0.0001536));
  Mp := Radians(134.9633964 + T * (477198.8675055 + T * (0.0087414 + T / 69699.0)));
  F  := Radians(93.2720950 + T * (483202.0175233 - T * 0.0036539));
  E  := 1 - T * (0.002516 + 0.0000074 * T);

  // 金星・木星・地球の扁平による補正項
  A1 := Radians(119.75 + 131.849 * T);
  A2 := Radians(53.09 + 479264.290 * T);
  A3 := Radians(313.45 + 481266.484 * T);

  SumL := 3958 * Sin(A1) + 1962 * Sin(Lp - F) + 318 * Sin(A2);
  SumR := 0;
  for LonTerm in LON_TERMS do
  begin
    Arg := LonTerm.D * D + LonTerm.M * M + LonTerm.Mp * Mp + LonTerm.F * F;
    SumL := SumL + LonTerm.SinL * Ecc(LonTerm.M) * Sin(Arg);
    SumR := SumR + LonTerm.CosR * Ecc(LonTerm.M) * Cos(Arg);
  end;

  SumB := -2235 * Sin(Lp) + 382 * Sin(A3) + 175 * Sin(A1 - F) + 175 * Sin(A1 + F)
        + 127 * Sin(Lp - Mp) - 115 * Sin(Lp + Mp);
  for LatTerm in LAT_TERMS do
  begin
    Arg := LatTerm.D * D + LatTerm.M * M + LatTerm.Mp * Mp + LatTerm.F * F;
    SumB := SumB + LatTerm.SinB * Ecc(LatTerm.M) * Sin(Arg);
  end;

  Lambda := FMod(RadToDeg(Lp) + SumL / 1e6, 360.0);
  if Lambda < 0 then
    Lambda := Lambda + 360.0;
  Beta := SumB / 1e6;
  Distance := 385000.56 + SumR / 1000;
end;

// 世界時のユリウス日 JD における、地球の中心を基準とした月の方位・高度と地平視差[度]
class procedure TMoonRiseSet.GeocentricHorizontal(JD, Latitude, Longitude: Double;
  out Azimuth, Altitude, Parallax: Double);
const
  DELTA_T = 69.0 / SecsPerDay; // 力学時と世界時の差（2020年代の値）
  EARTH_RADIUS = 6378.14;      // 地球の赤道半径 [km]
var
  T, Lambda, Beta, Distance, Eps, RA, Decl, Sidereal, HA: Double;
begin
  Position(JD + DELTA_T, Lambda, Beta, Distance);
  Lambda := DegToRad(Lambda);
  Beta := DegToRad(Beta);
  T := (JD - 2451545.0) / 36525.0;

  // 黄道座標 → 赤道座標
  Eps := DegToRad(23.4392911 - 0.0130042 * T);
  RA := ArcTan2(Sin(Lambda) * Cos(Eps) - Tan(Beta) * Sin(Eps), Cos(Lambda));
  Decl := ArcSin(Sin(Beta) * Cos(Eps) + Cos(Beta) * Sin(Eps) * Sin(Lambda));

  // グリニッジ平均恒星時から時角を求め、高度に変換
  Sidereal := FMod(280.46061837 + 360.98564736629 * (JD - 2451545.0)
    + 0.000387933 * T * T, 360.0);
  HA := DegToRad(Sidereal + Longitude) - RA;
  Latitude := DegToRad(Latitude);
  Altitude := RadToDeg(ArcSin(EnsureRange(Sin(Latitude) * Sin(Decl)
    + Cos(Latitude) * Cos(Decl) * Cos(HA), -1.0, 1.0)));
  Azimuth := RadToDeg(ArcTan2(-Cos(Decl) * Sin(HA),
    Sin(Decl) * Cos(Latitude) - Cos(Decl) * Cos(HA) * Sin(Latitude)));
  if Azimuth < 0 then
    Azimuth := Azimuth + 360.0;

  Parallax := RadToDeg(ArcSin(EARTH_RADIUS / Distance));
end;

// 世界時のユリウス日 JD における、出入りの基準高度から測った月の中心の高度[度]。
// 正なら地平線上、負なら地平線下
class function TMoonRiseSet.HeightAboveHorizon(JD, Latitude, Longitude: Double): Double;
var
  Azimuth, Altitude, Parallax: Double;
begin
  GeocentricHorizontal(JD, Latitude, Longitude, Azimuth, Altitude, Parallax);
  Result := Altitude - Parallax + REFRACTION;
end;

class procedure TMoonRiseSet.Horizontal(ATime: TDateTime;
  Latitude, Longitude, TimeZone: Double; out Azimuth, Altitude: Double);
var
  Parallax: Double;
begin
  GeocentricHorizontal(DateTimeToJulianDate(ATime) - TimeZone / HoursPerDay,
    Latitude, Longitude, Azimuth, Altitude, Parallax);
  // 地表から見ると、視差の分だけ低く見える（天頂では 0、地平線で最大）
  Altitude := Altitude - Parallax * Cos(DegToRad(Altitude));
end;

// 力学時のユリウス日 JDE における月と太陽の黄経差[度]（0～360、0 が朔）
class function TMoonRiseSet.Elongation(JDE: Double): Double;
var
  T, M, SunLon, Lambda, Beta, Distance: Double;
begin
  // 太陽の黄経（中心差と光行差を含む。章動は月と打ち消し合うので省く）
  T := (JDE - 2451545.0) / 36525.0;
  M := DegToRad(FMod(357.52911 + T * (35999.05029 - 0.0001537 * T), 360.0));
  SunLon := 280.46646 + T * (36000.76983 + T * 0.0003032)
    + Sin(M) * (1.914602 - T * (0.004817 + 0.000014 * T))
    + Sin(2 * M) * (0.019993 - 0.000101 * T)
    + Sin(3 * M) * 0.000289
    - 0.00569;

  Position(JDE, Lambda, Beta, Distance);
  Result := FMod(Lambda - SunLon, 360.0);
  if Result < 0 then
    Result := Result + 360.0;
end;

class function TMoonRiseSet.Age(ADate: TDateTime; TimeZone: Double): Double;
const
  DEGREES_PER_DAY = 360.0 / 29.530589; // 黄経差が1日に増える平均の角度
  DELTA_T = 69.0 / SecsPerDay;         // 力学時と世界時の差（2020年代の値）
  ITERATIONS = 10;
var
  Noon, NewMoon, Diff: Double;
  i: Integer;
begin
  Noon := DateTimeToJulianDate(DateOf(ADate)) + 0.5 - TimeZone / HoursPerDay + DELTA_T;

  // 平均の速さで直前の朔を見積もり、黄経差が 0 になる時刻へ近づける
  NewMoon := Noon - Elongation(Noon) / DEGREES_PER_DAY;
  for i := 1 to ITERATIONS do
  begin
    Diff := Elongation(NewMoon);
    if Diff > 180 then
      Diff := Diff - 360;
    NewMoon := NewMoon - Diff / DEGREES_PER_DAY;
  end;
  Result := Noon - NewMoon;
end;

class function TMoonRiseSet.IlluminatedFraction(ADate: TDateTime; TimeZone: Double): Double;
const
  DELTA_T = 69.0 / SecsPerDay;  // 力学時と世界時の差（2020年代の値）
  SUN_DISTANCE = 149597870.7;   // 太陽までの平均距離 [km]
var
  Noon, Lambda, Beta, Distance, Psi, PhaseAngle: Double;
begin
  Noon := DateTimeToJulianDate(DateOf(ADate)) + 0.5 - TimeZone / HoursPerDay + DELTA_T;
  Position(Noon, Lambda, Beta, Distance);

  // 地球から見た月と太陽の離角 → 月から見た太陽と地球の角度（位相角）
  Psi := ArcCos(Cos(DegToRad(Beta)) * Cos(DegToRad(Elongation(Noon))));
  PhaseAngle := ArcTan2(SUN_DISTANCE * Sin(Psi), Distance - SUN_DISTANCE * Cos(Psi));
  Result := (1 + Cos(PhaseAngle)) / 2;
end;

class function TMoonRiseSet.Calc(ADate: TDateTime; Latitude, Longitude: Double;
  TimeZone: Double): TMoonRiseSetResult;
const
  STEP_COUNT = 144;     // 10分間隔で調べる
  BISECT_COUNT = 16;    // 10分 / 2^16 ≒ 0.01秒
var
  Day: TDateTime;
  JD0, T0, T1, H0, H1, Lo, Hi, Mid: Double;
  i, k: Integer;
begin
  Result := Default(TMoonRiseSetResult);
  Day := DateOf(ADate);
  JD0 := DateTimeToJulianDate(Day) - TimeZone / HoursPerDay; // 地方時の0時

  T0 := 0;
  H0 := HeightAboveHorizon(JD0, Latitude, Longitude);
  Result.AboveAtStart := H0 >= 0;

  for i := 1 to STEP_COUNT do
  begin
    T1 := i / STEP_COUNT;
    H1 := HeightAboveHorizon(JD0 + T1, Latitude, Longitude);
    if (H0 >= 0) <> (H1 >= 0) then
    begin
      Lo := T0;
      Hi := T1;
      for k := 1 to BISECT_COUNT do
      begin
        Mid := (Lo + Hi) / 2;
        if (HeightAboveHorizon(JD0 + Mid, Latitude, Longitude) >= 0) = (H0 >= 0) then
          Lo := Mid
        else
          Hi := Mid;
      end;

      if (H1 >= 0) and not Result.HasRise then
      begin
        Result.HasRise := True;
        Result.Moonrise := Day + Lo;
      end
      else if (H1 < 0) and not Result.HasSet then
      begin
        Result.HasSet := True;
        Result.Moonset := Day + Lo;
      end;
    end;
    T0 := T1;
    H0 := H1;
  end;
end;

end.
