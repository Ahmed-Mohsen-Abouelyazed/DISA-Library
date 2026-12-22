FUNCTION FC_FIFO_Push : BOOL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Utilities';
  VERSION := '1.0.0';
  TITLE := 'FIFO circular buffer push operation';
}
VAR_INPUT
    xExecute : BOOL;
    xData : BOOL;
END_VAR
VAR_IN_OUT
    fifo : typeFIFO;
END_VAR
VAR_STAT
    stat_b_busy : BOOL := FALSE;
END_VAR

IF xExecute AND NOT stat_b_busy THEN
    IF fifo.Sts.Count < fifo.Par.Capacity THEN
        fifo.Data[fifo.Sts.Head] := xData;
        fifo.Sts.Head := (fifo.Sts.Head + 1) MOD fifo.Par.Capacity;
        fifo.Sts.Count := fifo.Sts.Count + 1;
        FC_FIFO_Push := TRUE;
    ELSE
        FC_FIFO_Push := FALSE;
    END_IF;
    stat_b_busy := TRUE;
ELSIF NOT xExecute THEN
    stat_b_busy := FALSE;
END_IF;