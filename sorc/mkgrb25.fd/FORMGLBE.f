C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    FORMGLBE    FORMS GLOBAL 2.5 deg GRIDS FROM ECMF DATA
C   PRGMMR: BOSTELMAN        ORG: NP11      DATE: 96-08-19
C
C ABSTRACT: From hemispheric quadrants this subroutine forms a global
C           2.5 x 2.5 degree grid.  Quadrant data is from 2.5 x 2.5 .
C           In the case of Tropical region data, a global Tropical
C           Band  2.5 degree grid is formed.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W BOSTELMAN - ORIGINATOR
C
C USAGE:    CALL  FORMGLBE (BDIN, IA, IAREA1, BDOUT, NPTS, GRDNO)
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
      SUBROUTINE FORMGLBE (BDIN, IA, IAREA1, BDOUT, NPTS, GRDNO)
C
      PARAMETER  (IGRDOUT  = 2,    IJ  = 144*73)
      PARAMETER  (IGRDOUTM =  255, IJM = 144*29)
C
      REAL       BDIN (*), BDOUT(*)
      REAL       GL25(144,73)
      REAL       T14529 (145,29), TR25(144,29)
C
      INTEGER    GRDNO, LATLON(48)
C
      SAVE
C
      DATA       ITEST  / 1/
      DATA       LAT1   /37/
      DATA       LAT11  /73/
      DATA       LATLON /  9,109,37,145,          9,73,37,109,
     &                     9, 37,37, 73,          9, 1,37, 37,
     &                     1, 55,15, 73,          1,37,15, 55,
     &                     1, 19,15, 37,          1, 1,15, 19,
     &                     9,109,37,145,          9,73,37,109,
     &                     9, 37,37, 73,          9, 1,37, 37 /
C
        NEXT  = 1
        IF (IAREA1 .EQ. 1) THEN  ! FORM LAT-LON GRID
          IF (IA .LT. 5) THEN
            IAX = IA
          ELSE
            IAX = IA + 4
          ENDIF
C
          IF (IAX .LT. 5) THEN
            LAT1 = 37
            LAT2 =  1
            INC  = -1
          ELSEIF (IAX .GT. 8 .AND. IAX .LT. 13) THEN
            LAT1 = 37
            LAT2 = 73
            INC  =  1
          ENDIF
C
          LLPTR = IAX * 4  -  3
          LN1   = LATLON(LLPTR + 1)
          LN2   = LATLON(LLPTR + 3)
          NEXT1 = 0
C
          IF (IAX .EQ. 1 .OR. IAX .EQ. 9) THEN
            LN2 = LN2 - 1  !  SKIP 360 DEGS E LONG.
            NEXT1 = 1
          ENDIF
C
          DO LAT = LAT1, LAT2, INC
            DO LON = LN1, LN2
              GL25(LON,LAT) = BDIN(NEXT)
              NEXT = NEXT + 1
            END DO
            NEXT = NEXT + NEXT1  !  SKIPS OVER 360 Deg E LONG
          END DO
C
C ..... Remove 360 deg Longitude column and flip grid so that point(1,1)
C ...... is located at 0.0 Degs E, 90.0 Degs N.
C
          IF (IAX .EQ. 4) THEN   ! save Northern Hemisphere grid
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
          IF (IAX .EQ. 12) THEN  ! save Global grid
            GRDNO = IGRDOUT
            NPTS  = IJ
            CALL XMOVEX (BDOUT, GL25, NPTS*8)
          ENDIF
        ELSEIF (IAREA1 .EQ. 5) THEN ! FORM TROPICAL BAND GRID
          IAX = IA
          LLPTR = IAX * 4  - 3
          LN1   = LATLON(LLPTR + 1)*2 - 1
          LN2   = LATLON(LLPTR + 3)*2 - 1
          DO LAT = 1, 29
            DO LON = LN1, LN2
              T14529(LON,LAT) = BDIN(NEXT)
              NEXT = NEXT + 1
            END DO
          END DO
C
          IF (IAX .EQ. 8) THEN   ! Complete Tropical Grid
            GRDNO = IGRDOUTM
            NPTS  = IJM
C .......  Strip off 360 Deg Lon. Column
            DO LAT = 1, 29
              DO LON = 1, 144
                TR25(LON,LAT) = T14529(LON,LAT)
              END DO
            END DO
            CALL XMOVEX (BDOUT, TR25, NPTS*8)
          ENDIF
        ENDIF
C
      RETURN
      END
