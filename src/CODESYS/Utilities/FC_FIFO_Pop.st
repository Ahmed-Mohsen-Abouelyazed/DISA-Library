FUNCTION FC_FIFO_Pop : BOOL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Utilities';
  VERSION := '1.0.0';
  TITLE := 'FIFO circular buffer pop operation';
}
VAR_INPUT
    xExecute : BOOL;
END_VAR
VAR_OUTPUT
    xData : BOOL;
END_VAR
VAR_IN_OUT
    fifo : typeFIFO;
END_VAR
VAR_STAT
    stat_b_busy : BOOL := FALSE;
END_VAR

IF xExecute AND NOT stat_b_busy THEN
    IF fifo.Sts.Count > 0 THEN
        xData := fifo.Data[fifo.Sts.Tail];
        fifo.Sts.Tail := (fifo.Sts.Tail + 1) MOD fifo.Par.Capacity;
        fifo.Sts.Count := fifo.Sts.Count - 1;
        FC_FIFO_Pop := TRUE;
    ELSE
        xData := FALSE;
        FC_FIFO_Pop := FALSE;
    END_IF;
    stat_b_busy := TRUE;
ELSIF NOT xExecute THEN
    stat_b_busy := FALSE;
END_IF;