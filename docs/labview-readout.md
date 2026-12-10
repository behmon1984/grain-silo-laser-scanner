# LabVIEW VIs, read without LabVIEW

The `.vi` files in [labview/](../labview/) are binary. This page is what could be recovered
from them on Linux, without LabVIEW, using
[pylabview](https://github.com/mefistotelis/pylabview) (commit `bc31b96`, 2026-11-26).

## How it was made

```bash
pip install ./pylabview            # from a clone of the repository
python -m pylabview.readRSRC -x -i labview/v2014/Measure.vi -m out/Measure/Measure.xml
```

One local change was needed: pylabview brute-forces the salt of the block-diagram
password hash (block `BDPW`) so that it can rebuild a file byte for byte. That loop runs
for many minutes per VI. Reading does not need it, and these VIs have no password (the
stored hash is the MD5 of an empty string), so the loop was skipped by raising an
exception before it in `scanForHashSalt()` (`pylabview/LVblock.py`). pylabview catches that
exception and carries on.

## What came out

- Versions: `labview/v2014/` is LabVIEW 14.0 (2014); `labview/current/` is LabVIEW 16.0 (2016).
  Both folders were extracted and give the same structure. The sections below are from `v2014`.
- 13 of 14 VIs extracted. The top-level `3DScanner.vi` fails in both folders with a pylabview
  error (`TypeError` in a type-descriptor sanity check). The two `.ctl` files in
  `labview/current/UserControls/` were not tried.
- Readable: the subVI call tree, front-panel and diagram labels, string constants, the
  structures used (loops, case structures, event structure), and the full source of every
  MathScript node.
- Not readable as such: built-in LabVIEW functions appear only as numeric `primIndex`
  values, and no picture of a block diagram can be made from the XML.

## Two volume methods inside the field software

`Measurement.vi` has nine MathScript nodes (LabVIEW's own MATLAB-like engine) and one
"MATLAB script" node, which calls an installed MATLAB.

- **Sector integral** (MathScript in `VolumeCalculator.vi`, called from `Measure.vi`):
  each ray is a radial profile, extended linearly to the wall and integrated as a solid of
  revolution over its 5° sector, plus a cylinder below the wall-edge height.
  [python/reproduce.py](../python/reproduce.py) ports it as the `sector` method. At
  0.75 t/m³ it reproduces the tonnage in the file names of 6 of the 9 scans of 22 July 2017
  to within 0.5 t. `0Origin 3225`, `3 t-2936` and `4 t-2932` do not match; the cause is
  unknown. The 0.75 t/m³ is inferred from that fit: the `Density` control's default value is
  in a compressed block that was not decoded.
- **Convex hull** (MATLAB script node in `Measurement.vi`): `convexHull` of a 3-D Delaunay
  triangulation plus the same cylinder, then `Weigh = convVolume*density/1000`. This is the
  method of the 2017 MATLAB analysis that gives 27.42 t in the removal test.

On the removal-test scans the two methods disagree: 20.15 t (sector) against 27.42 t
(hull) at 0.85 t/m³, for 29.3 t weighed.

## Per-VI summary (`labview/v2014`)


### 3DScanner.vi

Not extracted.


### Calculator.vi

- Block diagram: 2 primitives, 0 subVI calls, 5 wires; structures: none listed

### Checksum.vi

- Block diagram: 1 primitives, 0 subVI calls, 6 wires; structures: {'forLoop': 1}

### Keypad.vi

- Block diagram: 10 primitives, 0 subVI calls, 45 wires; structures: {'whileLoop': 1, 'caseSel': 1, 'select': 1}
- Labels/constants:  10 , Disabled, Key Focus, Keypad.vi, Value, element, keep monitoring the menu, millisecond multiple, regular expression, value out

### Measure.vi

- Block diagram: 72 primitives, 12 subVI calls, 383 wires; structures: {'whileLoop': 6, 'caseSel': 14, 'select': 14, 'flatSequence': 1, 'mathScriptNode': 1}
- Calls: `Simple Error Handler.vi`, `VolumeCalculator.vi`, `Wait2Complete.vi`
- Labels/constants:  Enabled ,  False ,  No Error ,  True , 1
2
3
4
5
6
, ??, Angle Adjustment, Calibration, Close, Close Lid, Create Horizontal angles, Create Vertical angles, Error, Function, Get Measured Data, Horiz factor, Horiz index, Initial, Measure.vi, MeasureCompleted, ReMeasure, Read MeasuredData after MeasureCompleted, Sensor has error, Sensor ready (TurnedOn & Calibrated), Simple Error Handler.vi, Speed, Turn Off, Turn On, Vert factor, VolumeCalculator.vi, Wait2Complete.vi, fi, index, index (row), milliseconds to wait, new element/subarray, teta, vat, z_max,  Œ·ÌÂ 70 œ—ÃÂ …

#### MathScript 1

```matlab
x=vat*sin(fi*pi/180)/1000;
z=z_max-(vat*cos(fi*pi/180))/1000;

if (vat==0)
  z=0;
end
```

#### MathScript 2

```matlab
x=vat*cos(teta*pi/180)/sin(fi*pi/180);
y=vat*sin(teta*pi/180)/sin(fi*pi/180);
z=z_max-(vat*cos(fi*pi/180));

```

### Measurement.vi

- Block diagram: 42 primitives, 24 subVI calls, 545 wires; structures: {'whileLoop': 1, 'caseSel': 13, 'select': 13, 'eventStruct': 1, 'mathScriptNode': 9}
- Calls: `Calculator.vi`, `HideWindow.vi`, `Keypad.vi`, `Measure.vi`, `Read and Write Controls to Automatic Config File.vi`, `SymmetryPercent.vi`, `VolumeCalculator.vi`, `indMarquee.vi`
- Labels/constants:  6 ,  False ,  True , 1
, 1
2
3
4
5
, 1
2
3
4
5
6
, 1
2
3
4
5
6
7
, 1
2
3
4
5
6
7
8
9
, 1
2
3
4
5
6
7
8
9
10
, 1
2
3
4
5
6
7
8
9
10
11
, 1
2
3
4
5
6
7
8
9
10
11
12
, ??, Accurate, Action, Angles, Average of two Line scans, Calculate & show SymmetryPercent, Calculator.vi, Caption.Size to Text?, Caption.Text, Close, Comparative Indicator, Comparative Scan, Complete Scan, Count on Diameter, CurveSymmetry, Density, Disable buttons, Disabled, Egress Scan, Enable DecimalSymbol, Express, HideWindow.vi, Horiz Start, Horiz Step, Horiz Stop, HorizStep, Initial, Keypad.vi, Line Scan …

#### MathScript 1

```matlab
    z3=(z1(1:end)+z2(1:end))/2;
x3=(x1(1:end)+x2(1:end))/2;

    x=[x1;x3;x2;x3];
    z=[z1;z3;z2;z3];

%Graph
zg=z;
xg=x;
```

#### MathScript 2

```matlab
    z3=(z1(1:end)+z2(1:end))/2;
x3=(x1(1:end)+x2(1:end))/2;
    z4=(z2(1:end)+z3(1:end))/2;
x4=(x2(1:end)+x3(1:end))/2;

    x=[x1;x3;x4;x2;x4;x3];
    z=[z1;z3;z4;z2;z4;z3];

%Graph
zg=z;
xg=x;
```

#### MathScript 3

```matlab
%faceColor  = [.9 0.6941 0];
    
rm=r_max+1.5;
zm=z_max+2.5;
sectors=360/vertStep;

for ii = 1:inter
    DT = delaunay(X,Y);
    x1 = mean(X(DT),2);
    y1 = mean(Y(DT),2);
    z1 = mean(Z(DT),2);

    if numel(X)+numel(x1) > maxpoints
        %warning('Too many points; reducing interpolation to N=%i.',ii-1)
        break
    end

    x2 = [X(:); x1(:)];
    y2 = [Y(:); y1(:)];
    z2 = [Z(:); z1(:)];
end
%% Plotting
 p = trisurf(delaunay(x2,y2),x2,y2,z2);

shading interp 
hold on

%zz=linspace(0,Z(dia_count),Z(dia_count)/0.3);
zz=0:0.5:min(Z(dia_count:dia_count:length(Z)));
[Xc,Yc,Zc]=cylinder(X(dia_count),sectors);
xc=repmat(Xc(1,:),length(zz),1);
yc=repmat(Yc(1,:),length(zz),1);
zc=zeros(length(zz),sectors+1);
for i=1:length(zz)-1
   zc(i,:)=zz(i);
end
zc(length(zz),:)=[Z(dia_count:dia_count:length(Z)) Z(dia_count)];
surf(xc,yc,zc)

[xi,yi]=meshgrid(-r_max:0.4:r_max);
zi=griddata(X,Y,Z,xi,yi);
surf(xi,yi,zi)

axis([-rm rm -rm rm 0 zm]);
view(3)

    DT = delaunayTriangulation(X',Y',Z'-Z(dia_count));
    [K,convVolume] = convexHull(DT);
    convVolume=convVolume+(pi*r_max^2*Z(dia_count));

title(sprintf('Volume = %6.2f m3    and    Weigh = %6.2f ton',     convVolume,     convVolume*density/1000));
```

#### MathScript 4

```matlab
    %DrawGraph([z1,z2],20,2,[-60,240;240,300],10,9.165)

    fi=(vertStart:vertStep:vertStop-vertStep)';
    %Xin=z_max*tan(fi*pi/180);

xz=[Xin Zin];
rows=~any(xz,2);
indices=find(rows);
if length(indices)>0
    xz(indices,:)=[];
    dia_count=dia_count-(length(Zin)-length(xz));
end
Xin=xz(:,1)+.5;
Zin=xz(:,2);


    for rev=1:size(Zin,1)/dia_count
        a_end=(Zin(rev*dia_count-1)-Zin(rev*dia_count-2))/(Xin(dia_count-1)-Xin(dia_count-2));
        b_end=-a_end*Xin(dia_count-1)+Zin(rev*dia_count-1);
        Zin(rev*dia_count)=a_end*r_max+b_end;
        Xin(rev*dia_count)=r_max;
    end
    if size(Zin,2)>1
        Zin=Zin';
    end
    

    X=zeros(360/vertStep/dia_count,1);
    Y=zeros(360/vertStep/dia_count,1);
    Z=zeros(360/vertStep/dia_count,1);
%dia_count=dia_count-1;
    last_len=0;
    for rev=1:size(Zin,1)/dia_count
        teta=(SectorAngle(rev,1):HorizStep:SectorAngle(rev,2)-HorizStep);
        %x=zeros(length(Xin)*length(teta),1);
        %y=zeros(length(Xin)*length(teta),1);
        %z=zeros(length(Xin)*length(teta),1);
        
%        for i=1:length(teta)
%           for j=1:length(Xin)
%              x((i-1)*length(Xin)+j)=Xin(j)*cos(teta(i)*pi/180);
%             y((i-1)*length(Xin)+j)=Xin(j)*sin(teta(i)*pi/180);
%                z((i-1)*length(Xin)+j)=Zin(rev*j);
%            end
%        end
                

        x=reshape(Xin((rev-1)*dia_count+1:rev*dia_count)*cos(teta*pi/180),dia_count*length(teta),1);
        y=reshape(Xin((rev-1)*dia_count+1:rev*dia_count)*sin(teta*pi/180),dia_count*length(teta),1);
        z=repmat(Zin((rev-1)*dia_count+1:rev*dia_count),length(teta),1);
        X(last_len+1:last_len+length(x))=x;
        Y(last_len+1:last_len+length(x))=y;
        Z(last_len+1:last_len+length(x))=z;
        
        last_len=last_len+length(x);

    end
```

#### MathScript 5

```matlab
dc=dc+1;
z=[z1,reshape(z2,[dc,length(z2)/dc])];
x=[x1,reshape(x2,[dc,length(x2)/dc])];

Sector_Angles=[
-70,250;
250,260;
260,270;
270,280;
280,290];
```

#### MathScript 6

```matlab
%z=[z1;reshape(z2,[20,length(z2)/20])];
z=[z1;z2];
x=[x1;x2];

Sector_Angles=[
-60,240;
240,250;
250,260;
260,270;
270,280;
280,290;
290,300];
```

#### MathScript 7

```matlab
%z=reshape(z1,[length(z1)/20,20])';




%Angles=[-10,5;5,20;20,35;35,50;...;335,350];
Angles=[hStart-hStep:hStep:hStop-hStep; hStart:hStep:hStop]';
```

### Parse.vi

- Block diagram: 11 primitives, 2 subVI calls, 61 wires; structures: {'caseSel': 2, 'select': 2}
- Calls: `Checksum.vi`, `Simple Error Handler.vi`
- Labels/constants:  103 ,  No Error , Additional, Checksum.vi, Code, Command Received, Command received successfully, Error, Measured Data, Measured data, Pane, Parse.vi, Progress, Simple Error Handler.vi, Status, Status response, code, error out, index, length, source, status, type of dialog (OK msg:1)

### SendLoop.vi

- Block diagram: 9 primitives, 3 subVI calls, 62 wires; structures: {'whileLoop': 1, 'caseSel': 1, 'select': 1}
- Calls: `Parse.vi`, `SensorCommunicator.vi`, `Simple Error Handler.vi`
- Labels/constants:  True , Code, Pane, Parse.vi, SensorCommunicator.vi, Simple Error Handler.vi, code, error out, milliseconds to wait, source, status, type of dialog (OK msg:1)

### SensorCommunicator.vi

- Block diagram: 9 primitives, 1 subVI calls, 59 wires; structures: {'caseSel': 2, 'select': 2, 'flatSequence': 1}
- Calls: `Checksum.vi`
- Labels/constants:  1..8 ,  True , Calculate Checksum, Checksum.vi, Close port, Convert ByteArray to String, Convert DelimitedString
to ByteArray, Delay before read, Read Device response, Send to Device, VISA Configure Serial Port, byte count, milliseconds to wait

### SymmetryPercent.vi

- Block diagram: 4 primitives, 0 subVI calls, 17 wires; structures: {'caseSel': 2, 'select': 2}
- Labels/constants:  True , dif, lower limit, sym, sym=(1-((dif-5)/95))*100;, upper limit

### Triangulation.vi

- Block diagram: 0 primitives, 0 subVI calls, 3 wires; structures: none listed
- Labels/constants: ??, HullVolume, MATLAB script, r_max, z_max

### VolumeCalculator.vi

- Block diagram: 2 primitives, 0 subVI calls, 21 wires; structures: {'caseSel': 1, 'select': 1, 'mathScriptNode': 1}
- Labels/constants:  True , ??, HorizStep, HullVolume, MathScript Node, Sector_Angles, dia_count, r_max, rev_count

#### MathScript 1

```matlab
%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Y in this script is heigh of point and equals to Z 
%%%%%%%%%%%%%%%%%%%%%%%%%%%
xz=[x; z]';
rows=~any(xz,2);
indices=find(rows);
if length(indices)>0
    xz(indices,:)=[];
    dia_count=dia_count-(length(z)-length(xz));
end
x=xz(:,1)+.5;
z=xz(:,2);

    for rev=1:rev_count
        a_end=(z(rev*dia_count-1)-z(rev*dia_count-2))/(x(rev*dia_count-1)-x(rev*dia_count-2));
        b_end=-a_end*x(rev*dia_count-1)+z(rev*dia_count-1);
        x(rev*dia_count)=r_max;
        z(rev*dia_count)=a_end*r_max+b_end;
    end

    if HorizStep==0
        SectorAngle=Sector_Angles;
    else
        if rev_count==1
            SectorAngle=[0,360];
        else
            SectorAngle=repmat([0,HorizStep],rev_count,1);
        end
    end

    SurfVolume=zeros(rev_count,1);
    for r=1:rev_count
        dia(:,1)=x(1:dia_count);
        dia(:,2)=z(1:dia_count)-z(dia_count);
        
        % a = (y2-y1)/(x2-x1)
        ab(:,1)=(dia(2:end,2)-dia(1:end-1,2))./(dia(2:end,1)-dia(1:end-1,1));
        % b = -a*x1+y1
        ab(:,2)=-ab(1:end,1).*dia(1:end-1,1)+dia(1:end-1,2);
        
        v=((SectorAngle(r,2)-SectorAngle(r,1))*pi/180)*((ab(1:end,1).*dia(2:end,1).^3./3+ab(1:end,2).*dia(2:end,1).^2./2)-(ab(1:end,1).*dia(1:end-1,1).^3./3+ab(1:end,2).*dia(1:end-1,1).^2./2));
        SurfVolume(r)=sum(v(:));
        %CylinderVolume(r)=pi*r_max^2*z(r*dia_count)*(SectorAngle(r,2)-SectorAngle(r,1))/360;
    end
    
    CylinderVolume=pi*r_max^2*z(dia_count:dia_count:rev_count*dia_count).*(SectorAngle(1:rev_count,2)-SectorAngle(1:rev_count,1))/360;
    HullVolume=sum(SurfVolume(:))+sum(CylinderVolume(:));
```

### Wait2Complete.vi

- Block diagram: 8 primitives, 2 subVI calls, 46 wires; structures: {'whileLoop': 1, 'caseSel': 1, 'select': 1}
- Calls: `SendLoop.vi`
- Labels/constants:  2, 4, 8 ,  Enabled , Additional, Code, Command Received, Function, Get Status, Pane, SendLoop.vi, Sensor Error, Status, Wait2Complete.vi, code, error out, milliseconds to wait, source, status

### indMarquee.vi

- Block diagram: 10 primitives, 0 subVI calls, 31 wires; structures: {'whileLoop': 1, 'caseSel': 1, 'select': 1}
- Labels/constants:  False , Pane, Value, length of bar, max value, milliseconds to wait
