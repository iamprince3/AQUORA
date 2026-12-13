PROGRAM PLC_PRG
VAR
    (* Simulation controls *)
    Sim_Run : BOOL := FALSE;
    Sim_Reset : BOOL := FALSE;

    (* Operating modes *)
    Auto_Mode : BOOL := TRUE;
    State : INT := 0;
    Run_Armed : BOOL := TRUE;

    System_Running : BOOL := FALSE;
    Auto_Active : BOOL := FALSE;
    Manual_Active : BOOL := FALSE;
    Mode_Change_Pending : BOOL := FALSE;

    (* Simulation timing *)
    Delta_Time : LREAL := 0.1;
    Simulation_Time : LREAL := 0.0;

    (* Tank geometry *)
    Tank_Area : LREAL := 2.0;
    Tank_Height : LREAL := 5.0;
    Tank_Capacity : LREAL := 10.0;

    (* Tank volumes *)
    TK101_Volume : LREAL := 2.0;
    TK102_Volume : LREAL := 2.0;
    TK103_Volume : LREAL := 2.0;

    (* Tank levels *)
    TK101_Level : LREAL := 1.0;
    TK102_Level : LREAL := 1.0;
    TK103_Level : LREAL := 1.0;

    (* Tank percentages *)
    TK101_Percent : LREAL := 20.0;
    TK102_Percent : LREAL := 20.0;
    TK103_Percent : LREAL := 20.0;

    (* Automatic flow profile *)
    Auto_Q_In : LREAL := 0.10;
    Auto_Q_12 : LREAL := 0.06;
    Auto_Q_23 : LREAL := 0.04;
    Auto_Q_Out : LREAL := 0.02;

    (* Manual flow commands *)
    Manual_Q_In : LREAL := 0.0;
    Manual_Q_12 : LREAL := 0.0;
    Manual_Q_23 : LREAL := 0.0;
    Manual_Q_Out : LREAL := 0.0;

    (* Active virtual flows *)
    Q_In : LREAL := 0.0;
    Q_12 : LREAL := 0.0;
    Q_23 : LREAL := 0.0;
    Q_Out : LREAL := 0.0;

    (* Transferred volumes *)
    DV_In : LREAL := 0.0;
    DV_12 : LREAL := 0.0;
    DV_23 : LREAL := 0.0;
    DV_Out : LREAL := 0.0;

    (* Virtual equipment indicators *)
    P101_Active : BOOL := FALSE;
    P102_Active : BOOL := FALSE;
    P103_Active : BOOL := FALSE;
    Transfer23_Active : BOOL := FALSE;

    (* Volume balance *)
    Total_Volume : LREAL := 6.0;
    Total_Inlet : LREAL := 0.0;
    Total_Outlet : LREAL := 0.0;
    Expected_Volume : LREAL := 6.0;
    Balance_Error : LREAL := 0.0;
    Balance_OK : BOOL := TRUE;

    (* Virtual measurements *)
    FT101_PV : LREAL := 0.0;
    FT102_PV : LREAL := 0.0;
    FT103_PV : LREAL := 0.0;
    FT104_PV : LREAL := 0.0;

    PT101_PV : LREAL := 1.0;
    AIT101_PV : LREAL := 7.0;

    (* Virtual current signals *)
    LT101_mA : LREAL := 4.0;
    LT102_mA : LREAL := 4.0;
    LT103_mA : LREAL := 4.0;

    FT101_mA : LREAL := 4.0;
    FT102_mA : LREAL := 4.0;
    FT103_mA : LREAL := 4.0;
    FT104_mA : LREAL := 4.0;

    PT101_mA : LREAL := 4.0;
    AIT101_mA : LREAL := 4.0;

    (* Instrument ranges *)
    Flow_Range : LREAL := 0.2;
    Pressure_Range : LREAL := 5.0;
    PH_Range : LREAL := 14.0;

    Instruments_OK : BOOL := FALSE;

    (* Scaled engineering values *)
    LT101_Scaled : LREAL := 1.0;
    LT102_Scaled : LREAL := 1.0;
    LT103_Scaled : LREAL := 1.0;

    FT101_Scaled : LREAL := 0.0;
    FT102_Scaled : LREAL := 0.0;
    FT103_Scaled : LREAL := 0.0;
    FT104_Scaled : LREAL := 0.0;

    PT101_Scaled : LREAL := 0.0;
    AIT101_Scaled : LREAL := 0.0;

    (* Model validation *)
    Scaling_Tolerance : LREAL := 0.000001;

    LT101_Error : LREAL := 0.0;
    LT102_Error : LREAL := 0.0;
    LT103_Error : LREAL := 0.0;

    Scaling_OK : BOOL := FALSE;
    Model_OK : BOOL := FALSE;

    (* M05 - Virtual PID Controller *)
    PID_Enable : BOOL := TRUE;
    PID_Active : BOOL := FALSE;

    PID_Setpoint : LREAL := 2.5;
    PID_SP_Active : LREAL := 2.5;
    PID_PV : LREAL := 1.0;
    PID_Previous_PV : LREAL := 1.0;
    PID_Error : LREAL := 0.0;

    PID_Kp : LREAL := 0.16;
    PID_Ki : LREAL := 0.0032;
    PID_Kd : LREAL := 0.0;

    PID_P : LREAL := 0.0;
    PID_I : LREAL := 0.0;
    PID_D : LREAL := 0.0;

    PID_I_Candidate : LREAL := 0.0;
    PID_Bias : LREAL := 0.06;

    PID_Raw_Output : LREAL := 0.0;
    PID_Output : LREAL := 0.0;
    PID_Output_Percent : LREAL := 0.0;

    PID_Min : LREAL := 0.0;
    PID_Max : LREAL := 0.2;

    PID_Saturated : BOOL := FALSE;
    PID_AntiWindup : BOOL := FALSE;

    (* Performance indicators *)
    PID_Tolerance : LREAL := 0.05;
    PID_At_Setpoint : BOOL := FALSE;
    PID_Absolute_Error : LREAL := 0.0;
    PID_IAE : LREAL := 0.0;
    (* HMI status messages *)
    HMI_System_Status : STRING(30) := 'STOPPED';
    HMI_Mode_Status : STRING(30) := 'IDLE';
    HMI_Model_Status : STRING(30) := 'CHECKING';
	    (* AQUORA M07 - Virtual Fault Diagnostics *)

    (* Virtual fault injection commands *)
    Inject_LT101_Fault : BOOL := FALSE;
    Inject_Flow_Fault : BOOL := FALSE;

    (* Independent diagnostic feedback signals *)
    Diag_LT101_mA : LREAL := 4.0;
    Diag_FT101_PV : LREAL := 0.0;
    Diag_Flow_Error : LREAL := 0.0;

    (* Diagnostic thresholds *)
    Alarm_High_Limit : LREAL := 90.0;
    Alarm_Low_Limit : LREAL := 10.0;
    Alarm_Flow_Tolerance : LREAL := 0.01;
    Alarm_PID_Tolerance : LREAL := 0.20;
    Diag_PID_Time : LREAL := 0.0;

    (* Individual alarms *)
    Alarm_High_Level : BOOL := FALSE;
    Alarm_Low_Level : BOOL := FALSE;
    Alarm_Sensor_Fault : BOOL := FALSE;
    Alarm_Flow_Fault : BOOL := FALSE;
    Alarm_Model_Fault : BOOL := FALSE;
    Alarm_PID_Deviation : BOOL := FALSE;

    (* Alarm management *)
    Alarm_Active : BOOL := FALSE;
    Alarm_Acknowledge : BOOL := FALSE;
    Alarm_Unacknowledged : BOOL := FALSE;

    Alarm_Count : UDINT := 0;
    Alarm_Mask : WORD := 0;
    Alarm_Previous_Mask : WORD := 0;
    Alarm_New_Mask : WORD := 0;

    Alarm_Last_Time : LREAL := 0.0;

    (* Diagnostic status *)
    Diagnostics_OK : BOOL := TRUE;
    Diagnostics_Status : STRING(40) := 'NORMAL';
END_VAR

(* AQUORA M01 TO M05 *)
(* SOFTWARE SIMULATION ONLY *)

Tank_Capacity := Tank_Area * Tank_Height;


(* SECTION 1 - STATE MACHINE *)

IF Sim_Reset THEN

    State := 0;
    Run_Armed := FALSE;

ELSIF NOT Sim_Run THEN

    State := 0;
    Run_Armed := TRUE;

ELSE

    CASE State OF

        0:
            IF Run_Armed THEN
                IF Auto_Mode THEN
                    State := 10;
                ELSE
                    State := 20;
                END_IF;
            END_IF;

        10:
            State := 10;

        20:
            State := 20;

    ELSE
        State := 0;
        Run_Armed := FALSE;

    END_CASE;

END_IF;

Auto_Active := State = 10;
Manual_Active := State = 20;

System_Running :=
    Auto_Active OR Manual_Active;

Mode_Change_Pending :=
    (Auto_Active AND NOT Auto_Mode)
    OR
    (Manual_Active AND Auto_Mode);


(* SECTION 2 - PID CONTROLLER *)

PID_Active := Auto_Active AND PID_Enable;

PID_SP_Active :=
    LIMIT(0.5, PID_Setpoint, 4.5);

PID_PV := LT101_Scaled;

PID_Error := PID_SP_Active - PID_PV;

PID_Bias :=
    LIMIT(0.0, Auto_Q_12, Flow_Range);

PID_Max := Flow_Range;

IF Sim_Reset THEN

    PID_P := 0.0;
    PID_I := 0.0;
    PID_D := 0.0;

    PID_I_Candidate := 0.0;
    PID_Raw_Output := 0.0;
    PID_Output := 0.0;

    PID_IAE := 0.0;

    PID_Saturated := FALSE;
    PID_AntiWindup := FALSE;

ELSIF PID_Active AND (Delta_Time > 0.0) THEN

    (* Proportional term *)

    PID_P := PID_Kp * PID_Error;

    (* Derivative on measurement *)

    PID_D := -PID_Kd *
        (PID_PV - PID_Previous_PV)
        / Delta_Time;

    (* Candidate integral term *)

    PID_I_Candidate :=
        PID_I +
        PID_Ki * PID_Error * Delta_Time;

    PID_Raw_Output :=
        PID_Bias +
        PID_P +
        PID_I_Candidate +
        PID_D;

    (* Conditional integration anti-windup *)

    IF
        ((PID_Raw_Output >= PID_Min)
        AND
        (PID_Raw_Output <= PID_Max))

        OR

        ((PID_Raw_Output > PID_Max)
        AND
        (PID_Error < 0.0))

        OR

        ((PID_Raw_Output < PID_Min)
        AND
        (PID_Error > 0.0))

    THEN

        PID_I := PID_I_Candidate;
        PID_AntiWindup := FALSE;

    ELSE

        PID_AntiWindup := TRUE;

    END_IF;

    (* Final controller output *)

    PID_Raw_Output :=
        PID_Bias + PID_P + PID_I + PID_D;

    PID_Output :=
        LIMIT(
            PID_Min,
            PID_Raw_Output,
            PID_Max
        );

    PID_Saturated :=
        (PID_Raw_Output > PID_Max)
        OR
        (PID_Raw_Output < PID_Min);

    (* Integral absolute error *)

    PID_IAE :=
        PID_IAE +
        ABS(PID_Error) * Delta_Time;

ELSE

    PID_P := 0.0;
    PID_I := 0.0;
    PID_D := 0.0;

    PID_I_Candidate := 0.0;
    PID_Raw_Output := 0.0;
    PID_Output := 0.0;

    PID_Saturated := FALSE;
    PID_AntiWindup := FALSE;

END_IF;

PID_Previous_PV := PID_PV;

PID_Output_Percent :=
    (PID_Output / Flow_Range) * 100.0;


(* SECTION 3 - VIRTUAL FLOW COMMANDS *)

CASE State OF

    10:

        IF PID_Enable THEN

            Q_In := PID_Output;

        ELSE

            Q_In :=
                LIMIT(0.0, Auto_Q_In, Flow_Range);

        END_IF;

        Q_12 :=
            LIMIT(0.0, Auto_Q_12, Flow_Range);

        Q_23 :=
            LIMIT(0.0, Auto_Q_23, Flow_Range);

        Q_Out :=
            LIMIT(0.0, Auto_Q_Out, Flow_Range);

    20:

        Q_In :=
            LIMIT(0.0, Manual_Q_In, Flow_Range);

        Q_12 :=
            LIMIT(0.0, Manual_Q_12, Flow_Range);

        Q_23 :=
            LIMIT(0.0, Manual_Q_23, Flow_Range);

        Q_Out :=
            LIMIT(0.0, Manual_Q_Out, Flow_Range);

ELSE

    Q_In := 0.0;
    Q_12 := 0.0;
    Q_23 := 0.0;
    Q_Out := 0.0;

END_CASE;


(* SECTION 4 - THREE TANK DIGITAL TWIN *)

IF Sim_Reset THEN

    TK101_Volume := 2.0;
    TK102_Volume := 2.0;
    TK103_Volume := 2.0;

    Simulation_Time := 0.0;
    Total_Inlet := 0.0;
    Total_Outlet := 0.0;

    DV_In := 0.0;
    DV_12 := 0.0;
    DV_23 := 0.0;
    DV_Out := 0.0;

ELSIF System_Running THEN

    DV_In := MIN(
        Q_In * Delta_Time,
        Tank_Capacity - TK101_Volume
    );

    DV_12 := MIN(
        MIN(Q_12 * Delta_Time, TK101_Volume),
        Tank_Capacity - TK102_Volume
    );

    DV_23 := MIN(
        MIN(Q_23 * Delta_Time, TK102_Volume),
        Tank_Capacity - TK103_Volume
    );

    DV_Out := MIN(
        Q_Out * Delta_Time,
        TK103_Volume
    );

    TK101_Volume :=
        TK101_Volume + DV_In - DV_12;

    TK102_Volume :=
        TK102_Volume + DV_12 - DV_23;

    TK103_Volume :=
        TK103_Volume + DV_23 - DV_Out;

    Total_Inlet := Total_Inlet + DV_In;
    Total_Outlet := Total_Outlet + DV_Out;

    Simulation_Time :=
        Simulation_Time + Delta_Time;

ELSE

    DV_In := 0.0;
    DV_12 := 0.0;
    DV_23 := 0.0;
    DV_Out := 0.0;

END_IF;


(* SECTION 5 - EQUIPMENT INDICATORS *)

P101_Active := DV_In > 0.0;
P102_Active := DV_12 > 0.0;
P103_Active := DV_Out > 0.0;
Transfer23_Active := DV_23 > 0.0;


(* SECTION 6 - TANK LEVELS *)

TK101_Level := TK101_Volume / Tank_Area;
TK102_Level := TK102_Volume / Tank_Area;
TK103_Level := TK103_Volume / Tank_Area;

TK101_Percent :=
    (TK101_Level / Tank_Height) * 100.0;

TK102_Percent :=
    (TK102_Level / Tank_Height) * 100.0;

TK103_Percent :=
    (TK103_Level / Tank_Height) * 100.0;


(* SECTION 7 - VOLUME CONSERVATION *)

Total_Volume :=
    TK101_Volume +
    TK102_Volume +
    TK103_Volume;

Expected_Volume :=
    6.0 + Total_Inlet - Total_Outlet;

Balance_Error :=
    ABS(Total_Volume - Expected_Volume);

Balance_OK :=
    Balance_Error < 0.000001;


(* SECTION 8 - VIRTUAL FLOW MEASUREMENTS *)

IF Delta_Time > 0.0 THEN

    FT101_PV := DV_In / Delta_Time;
    FT102_PV := DV_12 / Delta_Time;
    FT103_PV := DV_Out / Delta_Time;
    FT104_PV := DV_23 / Delta_Time;

ELSE

    FT101_PV := 0.0;
    FT102_PV := 0.0;
    FT103_PV := 0.0;
    FT104_PV := 0.0;

END_IF;


(* SECTION 9 - VIRTUAL CURRENT SIGNALS *)

LT101_mA :=
    4.0 + 16.0 * (TK101_Level / Tank_Height);

LT102_mA :=
    4.0 + 16.0 * (TK102_Level / Tank_Height);

LT103_mA :=
    4.0 + 16.0 * (TK103_Level / Tank_Height);

FT101_mA :=
    4.0 + 16.0 * (FT101_PV / Flow_Range);

FT102_mA :=
    4.0 + 16.0 * (FT102_PV / Flow_Range);

FT103_mA :=
    4.0 + 16.0 * (FT103_PV / Flow_Range);

FT104_mA :=
    4.0 + 16.0 * (FT104_PV / Flow_Range);

PT101_mA :=
    4.0 + 16.0 * (PT101_PV / Pressure_Range);

AIT101_mA :=
    4.0 + 16.0 * (AIT101_PV / PH_Range);


(* SECTION 10 - INSTRUMENT VALIDATION *)

Instruments_OK :=
    (LT101_mA >= 4.0) AND (LT101_mA <= 20.0)
    AND
    (LT102_mA >= 4.0) AND (LT102_mA <= 20.0)
    AND
    (LT103_mA >= 4.0) AND (LT103_mA <= 20.0)
    AND
    (FT101_mA >= 4.0) AND (FT101_mA <= 20.0)
    AND
    (FT102_mA >= 4.0) AND (FT102_mA <= 20.0)
    AND
    (FT103_mA >= 4.0) AND (FT103_mA <= 20.0)
    AND
    (FT104_mA >= 4.0) AND (FT104_mA <= 20.0)
    AND
    (PT101_mA >= 4.0) AND (PT101_mA <= 20.0)
    AND
    (AIT101_mA >= 4.0) AND (AIT101_mA <= 20.0);


(* SECTION 11 - ANALOG SCALING *)

LT101_Scaled :=
    ((LT101_mA - 4.0) / 16.0) * Tank_Height;

LT102_Scaled :=
    ((LT102_mA - 4.0) / 16.0) * Tank_Height;

LT103_Scaled :=
    ((LT103_mA - 4.0) / 16.0) * Tank_Height;

FT101_Scaled :=
    ((FT101_mA - 4.0) / 16.0) * Flow_Range;

FT102_Scaled :=
    ((FT102_mA - 4.0) / 16.0) * Flow_Range;

FT103_Scaled :=
    ((FT103_mA - 4.0) / 16.0) * Flow_Range;

FT104_Scaled :=
    ((FT104_mA - 4.0) / 16.0) * Flow_Range;

PT101_Scaled :=
    ((PT101_mA - 4.0) / 16.0) * Pressure_Range;

AIT101_Scaled :=
    ((AIT101_mA - 4.0) / 16.0) * PH_Range;


(* SECTION 12 - SCALING VALIDATION *)

LT101_Error :=
    ABS(LT101_Scaled - TK101_Level);

LT102_Error :=
    ABS(LT102_Scaled - TK102_Level);

LT103_Error :=
    ABS(LT103_Scaled - TK103_Level);

Scaling_OK :=
    Instruments_OK
    AND (LT101_Error < Scaling_Tolerance)
    AND (LT102_Error < Scaling_Tolerance)
    AND (LT103_Error < Scaling_Tolerance)
    AND (ABS(FT101_Scaled - FT101_PV) < Scaling_Tolerance)
    AND (ABS(FT102_Scaled - FT102_PV) < Scaling_Tolerance)
    AND (ABS(FT103_Scaled - FT103_PV) < Scaling_Tolerance)
    AND (ABS(FT104_Scaled - FT104_PV) < Scaling_Tolerance)
    AND (ABS(PT101_Scaled - PT101_PV) < Scaling_Tolerance)
    AND (ABS(AIT101_Scaled - AIT101_PV) < Scaling_Tolerance);


(* SECTION 13 - PID PERFORMANCE *)

PID_Absolute_Error :=
    ABS(PID_SP_Active - LT101_Scaled);

PID_At_Setpoint :=
    PID_Active
    AND
    (PID_Absolute_Error <= PID_Tolerance);


(* SECTION 14 - FINAL MODEL VALIDATION *)

Model_OK :=
    Balance_OK
    AND Instruments_OK
    AND Scaling_OK;
	(* AQUORA M06.7 - HMI Status Messages *)

IF System_Running THEN
    HMI_System_Status := 'RUNNING';
ELSE
    HMI_System_Status := 'STOPPED';
END_IF;


CASE State OF

    10:
        HMI_Mode_Status := 'AUTOMATIC';

    20:
        HMI_Mode_Status := 'MANUAL';

ELSE
    HMI_Mode_Status := 'IDLE';

END_CASE;


IF Model_OK THEN
    HMI_Model_Status := 'VALIDATED';
ELSE
    HMI_Model_Status := 'CHECK REQUIRED';
END_IF;
(* ====================================== *)
(* AQUORA M07 - FAULT DIAGNOSTICS          *)
(* SOFTWARE SIMULATION ONLY               *)
(* ====================================== *)


(* SECTION 1 - VIRTUAL FAULT INJECTION *)

IF Inject_LT101_Fault THEN
    Diag_LT101_mA := 0.0;
ELSE
    Diag_LT101_mA := LT101_mA;
END_IF;

IF Inject_Flow_Fault THEN
    Diag_FT101_PV := 0.0;
ELSE
    Diag_FT101_PV := FT101_Scaled;
END_IF;


(* SECTION 2 - LEVEL DIAGNOSTICS *)

Alarm_High_Level :=
    (TK101_Percent >= Alarm_High_Limit)
    OR
    (TK102_Percent >= Alarm_High_Limit)
    OR
    (TK103_Percent >= Alarm_High_Limit);

Alarm_Low_Level :=
    (TK101_Percent <= Alarm_Low_Limit)
    OR
    (TK102_Percent <= Alarm_Low_Limit)
    OR
    (TK103_Percent <= Alarm_Low_Limit);


(* SECTION 3 - SENSOR DIAGNOSTICS *)

Alarm_Sensor_Fault :=
    (Diag_LT101_mA < 3.8)
    OR
    (Diag_LT101_mA > 20.5);


(* SECTION 4 - FLOW DIAGNOSTICS *)

Diag_Flow_Error :=
    ABS(FT101_Scaled - Diag_FT101_PV);

Alarm_Flow_Fault :=
    System_Running
    AND
    (Diag_Flow_Error > Alarm_Flow_Tolerance);


(* SECTION 5 - MODEL DIAGNOSTICS *)

Alarm_Model_Fault := NOT Model_OK;


(* SECTION 6 - PID DIAGNOSTICS *)

IF Sim_Reset OR NOT PID_Active THEN

    Diag_PID_Time := 0.0;

ELSE

    Diag_PID_Time :=
        Diag_PID_Time + Delta_Time;

END_IF;

Alarm_PID_Deviation :=
    PID_Active
    AND (Diag_PID_Time >= 180.0)
    AND
    (PID_Absolute_Error > Alarm_PID_Tolerance);


(* SECTION 7 - ALARM BITMASK *)

Alarm_Mask := WORD#0;

IF Alarm_High_Level THEN
    Alarm_Mask := Alarm_Mask OR WORD#1;
END_IF;

IF Alarm_Low_Level THEN
    Alarm_Mask := Alarm_Mask OR WORD#2;
END_IF;

IF Alarm_Sensor_Fault THEN
    Alarm_Mask := Alarm_Mask OR WORD#4;
END_IF;

IF Alarm_Flow_Fault THEN
    Alarm_Mask := Alarm_Mask OR WORD#8;
END_IF;

IF Alarm_Model_Fault THEN
    Alarm_Mask := Alarm_Mask OR WORD#16;
END_IF;

IF Alarm_PID_Deviation THEN
    Alarm_Mask := Alarm_Mask OR WORD#32;
END_IF;


(* SECTION 8 - NEW ALARM DETECTION *)

Alarm_New_Mask :=
    Alarm_Mask AND NOT Alarm_Previous_Mask;

Alarm_Active :=
    Alarm_Mask <> WORD#0;


(* SECTION 9 - ALARM MANAGEMENT *)

IF Sim_Reset THEN

    Alarm_Count := 0;
    Alarm_Last_Time := 0.0;

    Alarm_Unacknowledged := FALSE;
    Alarm_Acknowledge := FALSE;

    Alarm_Previous_Mask := WORD#0;

ELSE

    IF Alarm_Acknowledge THEN

        Alarm_Unacknowledged := FALSE;
        Alarm_Acknowledge := FALSE;

    END_IF;

    IF Alarm_New_Mask <> WORD#0 THEN

        Alarm_Count := Alarm_Count + 1;

        Alarm_Last_Time := Simulation_Time;

        Alarm_Unacknowledged := TRUE;

    END_IF;

    Alarm_Previous_Mask := Alarm_Mask;

END_IF;


(* SECTION 10 - DIAGNOSTIC STATUS *)

Diagnostics_OK := NOT Alarm_Active;

IF Alarm_Unacknowledged THEN

    Diagnostics_Status := 'UNACKNOWLEDGED ALARM';

ELSIF Alarm_Active THEN

    Diagnostics_Status := 'ACTIVE ALARM';

ELSE

    Diagnostics_Status := 'NORMAL';

END_IF;
