C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    FORMGLBU    FORMS GLOBAL 2.5 deg GRIDS FROM ECMF DATA
C   PRGMMR: BOSTELMAN        ORG: NP11      DATE: 99-08-05
C
C ABSTRACT: From hemispheric thirds this subroutine forms a global
C           2.5 x 2.5 degree grid.  Third data is from 2.5 x 2.5 .
C
C PROGRAM HISTORY LOG:
C   96-08-19  W BOSTELMAN - ORIGINATOR
C
C USAGE:    CALL  FORMGLBU (BDIN, IA, IAREA1, BDOUT, NPTS, GRDNO)
C   INPUT ARGUMENT LIST:
C     BDIN     - Unpacked GRIB data
C     IA       - Area no. to process
C     IAREA1   - First no. of area list
C
C   OUTPUT ARGUMENT LIST: NONE
C     BDOUT    - Complete global data field
C     NPTS     - no. of points in field
C     GRDNO    - Grid type no. for GRIB bulletin
C
C   SUBPROGRAMS CALLED:
C     LIBRARY: XMOVEX
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE FORMGLBU (BDIN, IA, IAREA1, BDOUT, NPTS, GRDNO)
C
      PARAMETER  (IGRDOUT  = 2,    IJ  = 144*73)
C
      REAL       BDIN (*), BDOUT(*)
      REAL       GL25(144,73)
C
      INTEGER    GRDNO, LATLON(12)
C
      SAVE
C
      DATA       ITEST  / 1/
      DATA       LAT1   /37/
      DATA       LAT11  /73/
      DATA       LATLON / 125, 173,  29, 77,  77, 125
     &                  , 125, 173,  29, 77,  77, 125/
C
        NEXT  = 1
          IAX = IA - 60
          IF (IAX .LT. 4) THEN
            LAT1 = 37
            LAT2 =  1
            INC  = -1
          ELSEIF (IAX .GT. 3 .AND. IAX .LT. 7) THEN
            LAT1 = 73
            LAT2 = 37
            INC  = -1
          ENDIF
C
          LLPTR = IAX *2 - 1
          LN1   = LATLON (LLPTR)
          LN2   = LATLON (LLPTR +1)
C
          DO LAT = LAT1, LAT2, INC
            DO LON = LN1, LN2
              IF (LON .LT. 145) THEN
                LONX = LON
              ELSE
                LONX = LON - 144
              ENDIF
              GL25(LONX,LAT) = BDIN(NEXT)
              NEXT = NEXT + 1
            END DO
          END DO
C
          IF (IAX .EQ. 3) THEN   ! save Northern Hemisphere grid
C ......  Copy N. Hemisphere to S. Hemisphere   
C ......  This maintains a global grid when S. Hemisphere is missing.
            DO J = 73, 38, -1
              DO I = 1, 144
                GL25(I,J) = GL25(I,74-J)
              END DO
            END DO
            GRDNO = IGRDOUT
            NPTS  = IJ
            CALL XMOVEX (BDOUT, GL25, NPTS*8)
          ENDIF
          IF (IAX .EQ. 6) THEN  ! save Global grid
            GRDNO = IGRDOUT
            NPTS  = IJ
            CALL XMOVEX (BDOUT, GL25, NPTS*8)
          ENDIF
C
      RETURN
      END
