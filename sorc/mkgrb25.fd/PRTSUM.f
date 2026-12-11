C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .
C SUBPROGRAM:    PRTSUM      PRINT BULLETIN PROCESSING INFORMATION
C   PRGMMR: BOSTELMAN        ORG: NP11       DATE: 96-08-19
C
C ABSTRACT: PRINTS A SUMMARY OF BULLETINS PROCESSED AND ERROR MESSAGES
C
C PROGRAM HISTORY LOG:
C   96-08-19  W.J. BOSTELMAN - ORIGINATOR
C
C USAGE:    CALL PRTSUM (IO_STS, JBULS, MSGX, NSTOP)
C
C   INPUT ARGUMENT LIST:
C     IO_STS - I*4,  KNTLR, KNTBUL, JTOTLB, NMISSB, MSGNO, ICTL, JSIZB
C     ...........   ,INDATE, NFILES, KERR 
C        KNTLR - NO. OF LOGICAL RECORDS READ
C        KNTBUL- NO. OF BULLETINS READ
C        JTOTLB- NO. OF GRIB BULLETINS PROCESSED
C        NMISSB- NO. OF MISSING GRIB BULLETINS
C        MSGNO - MESSAGE NO. FOR ERROR NO.
C        IDCNTR- Originating Center ID.
C        JSIZB - SIZE OF BULLETIN
C        INDATE- REFERENCE DATE FOR RUN
C        NFILES- NO. OF OUTPUT FILES USED
C        KERR  - Error return from unpacking routine
C     JBULS  - Processing counter of bulletins
C
C   OUTPUT ARGUMENT LIST:
C     MSGX   - C*50, MESSAGE FOR LOG AND JOB OUTPUT
C     NSTOP  - I*4,  STOP NO.
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE PRTSUM (IO_STS, JBULS, MSGX, NSTOP)
C
      CHARACTER*4  FMT, IDCNTR
      CHARACTER*41 MSG1
      CHARACTER*50 MSG2, MSG3, MSG4, MSG5, MSGX
C
      INTEGER     IDC
      INTEGER     IO_STS(*) ! USES VARIABLE LIST ABOVE
      INTEGER     JBULS(*)
C
      EQUIVALENCE (IDC, IDCNTR)
C
      SAVE
C
      DATA  MSG1  / '           - GRIB BULLETINS WRITTEN.:'/
      DATA  MSG2  /' - MKGRB25,    INPUT GRIB FILE OPEN ERROR.    :'/
      DATA  MSG3  /' - MKGRB25,    INPUT GRIB FILE DETECTED EOF.  :'/
      DATA  MSG4  /' - MKGRB25,                                  .:'/
      DATA  MSG5  /' - MKGRB25,    INPUT DATA FILE READ ERROR.    :'/
      DATA  KPRT  / 6 /
C
         JTOTLB = 0
         KNTLR  = IO_STS(1)
         KNTBUL = IO_STS(2)
         NMISSB = IO_STS(4)
         MSGNO  = IO_STS(5)
         IDC    = IO_STS(6)
         INDATE = IO_STS(8)
         NFILES = IO_STS(9)
C
         DO J = 1, NFILES
           JTOTLB= JTOTLB + JBULS(J)
         END DO
C
C......  PRINT INPUT-OUTPUT SUMMARY.
C
         WRITE(KPRT,*)
         WRITE(KPRT,*) ' NO. OF LOGICAL RECORDS READ ...... ', KNTLR
         WRITE(KPRT,*) ' NO. OF BULLETINS READ ............ ', KNTBUL
         WRITE(KPRT,*) ' NO. OF GRIB BULLETINS PROCESSED... ', JTOTLB
CCC      WRITE(KPRT,*) ' NO. OF MISSING BULLETINS ......... ', NMISSB
C
         MSGX = ' '
         NSTOP = 0
         IF (JTOTLB .GT. 0) THEN
C............ PREPARE CONSOLE MESSAGE FOR NORMAL CONDITION ........
           WRITE (FMT, 10) JTOTLB
  10       FORMAT(I4)
           MSG1(1:4)= FMT
           MSG1(6:9)= IDCNTR
           MSGX = MSG1
           NSTOP = 0
         ELSE
C.........  PRINT ERROR MESSAGES .........
C
           MSGX= '  Unable to Process! No '// IDCNTR //' Data  .:'
           NSTOP = 40
           WRITE (KPRT,*)
           WRITE(KPRT,120) MSGNO, INDATE
           WRITE (KPRT,*)
           WRITE(KPRT,120) MSGNO, INDATE
           WRITE (KPRT,*)
           WRITE(KPRT,120) MSGNO, INDATE
  120 FORMAT (' **** MSG #',I3,', DATE:',Z16,' NO GRIB BULLETINS '
     &       ,'FOUND, STOPPING IN MKGRB25..... CHECK SYS DATE AND TRANS'
     &       ,' STATUS  ***')
C
C ............. SPECIFIC ERROR MESSAGES ................
C
           IF (MSGNO .EQ. 10) THEN
             WRITE (KPRT,*)
             WRITE(KPRT,*) ' ***  ',MSG2,'  ***'
             MSGX = MSG2
             NSTOP = 40
           ELSE IF (MSGNO .EQ. 20) THEN
             WRITE (KPRT,*)
             WRITE(KPRT,*) ' ***  ',MSG3,'  ***'
             MSGX = MSG3
             NSTOP = 40
           ELSE IF (MSGNO .EQ. 30) THEN
             WRITE (KPRT,*)
             WRITE(KPRT,*) ' ***  ',MSG5,'  ***'
             MSGX = MSG5
             NSTOP = 30
           ENDIF
         ENDIF
         RETURN
       END
