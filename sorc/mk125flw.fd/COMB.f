C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM: COMB           COMBINES THINNED GRIDS TO FORM GLOBAL GRD
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Combines 8 thinned grids to produce global thinned grid
C
C PROGRAM HISTORY LOG:
C   93-10-20  S.D. TURNER  - Originator
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL  COMB(SDATA,DATA,IPNTS,NUMBER,VALQ,NROW,LENG)
C   INPUT ARGUMENT LIST:
C     SDATA    - REAL, Input data
C     IPNTS    - I*4 , No. of points in a row for each area
C     VALQ     - I*4 , No. of rows on input grid
C   OUTPUT ARGUMENT LIST:
C     DATA     - REAL, Output data
C     NUMBER   - I*4 , No. of points in a row of combined grids
C     NROW     - I*4 , No. of rows on output grid
C     LENG     - I*4 , Length of output array
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE COMB(SDATA,DATA,IPNTS,NUMBER,VALQ,NROW,LENG)
C
C STRUCTURE:
C
C 1. SET UP LOOP CONTROLS
C 2. COMBINE DATA ROW BY ROW
C 3. SET NUMBER OF POINTS IN EACH ROW
C
      IMPLICIT NONE
C
      INTEGER
     * IPNTS(8,100)         ! NUMBER OF POINTS IN A ROW FOR EACH AREA
     *,NUMBER(145)          ! NUMBER OF POINTS IN A ROW OF COMBINED GRID
     *,VALQ                 ! NUMBER OF ROWS ON INPUT GRID
     *,NROW                 ! NUMBER OF ROWS ON OUTPUT GRID
     *,LENG                 ! LENGTH OF OUTPUT ARRAY
     *,ICOUNT               ! POSITION COUNTER
     *,JCOUNT               ! POSITION COUNTER
     *,KCOUNT               ! POSITION COUNTER
     *,AREA1                ! AREA CONTROL
     *,AREA2                ! AREA CONTROL
     *,NPOINT               ! NUMBER OF POINTS IN OUTPUT ARRAY
     *,NUM                  ! NUMBER OF POINTS IN ROW
     *,IROW                 ! START ROW FOR COMBINING
     *,II,IJ,IA,IB,IC,ID    ! DO LOOP CONTROL
      REAL
     * SDATA(3447,8)        ! INPUT DATA
     *,DATA(26616)          ! OUTPUT DATA
C ---------------------------------------------------------------------
C
C* 1. SET UP LOOP CONTROLS
C
C     PRINT*,' INSIDE COMBINE'
      JCOUNT = 1
      ICOUNT = 1
      NROW   = VALQ * 2 - 1
      NUM    = 0
C
C LOOP THROUGH HEMISHERES
C
      DO IA =1,2
        IF (IA.EQ.1) THEN
          AREA1 = 1
          AREA2 = 4
          IROW  = 1
        ELSE
          AREA1 = 5
          AREA2 = 8
          IROW  = 2
C         PRINT*,'JCOUNT = ',JCOUNT
          JCOUNT = IPNTS(5,1) + 1
C         PRINT*,'JCOUNT = ',JCOUNT
        ENDIF
C
C ----------------------------------------------------------------------
C
C* 2. COMBINE DATA ROW BY ROW
C
C LOOP THROUGH ROWS
C
        DO IB = IROW,VALQ
          NUM    = NUM + 1
          KCOUNT = JCOUNT
          NPOINT = 0
C
C LOOP THROUGH AREAS
C
          DO IC = AREA1,AREA2
            JCOUNT = KCOUNT
C
C LOOP THROUGH POINTS IN EACH ROW
C
            DO ID = 1,IPNTS(IC,IB)
              IF (ID.NE.IPNTS(IC,IB)) THEN
                DATA(ICOUNT) = SDATA(JCOUNT,IC)
                ICOUNT = ICOUNT + 1
                JCOUNT = JCOUNT + 1
                NPOINT = NPOINT + 1
              ELSE
                JCOUNT = JCOUNT + 1
              ENDIF
            ENDDO
          ENDDO
C
C ----------------------------------------------------------------------
C
C* 3. SET NUMBER OF POINTS IN EACH ROW
C
          NUMBER(NUM) = NPOINT
        ENDDO
      ENDDO
      LENG = ICOUNT - 1
C     PRINT*,'ICOUNT = ',ICOUNT
C     PRINT*,'LENG   = ',LENG
      RETURN
      END
