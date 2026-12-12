      program ukauxfld
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK                                  
C                .      .    .                                       .  
C MAIN PROGRAM: UKAUXFLD
C   PRGMMR: KUMAR            ORG: NP12        DATE: 1999-08-30
C                                                                       
C ABSTRACT:  CALCULATES GEOSTROPHIC VORTICITY,500-1000 MB THICKNESS,    
C   AND D+8 500 MB DEPARTURE-FROM-NORMAL FIELDS GIVEN THE MSL PRESSURE  
C   AND 500 MB HEIGHT FIELDS.  THIS PARTICULAR APPLICATION CREATES      
C   THESE AUXILIARY FIELDS USING THE ECMWF INPUT DATA AND ADDS THEM TO  
C   THE RANDOM ACCESS FILE FROM WHICH THE INPUT IS READ.  IN ADDITION,  
C   SUBSETS OF THE MSL PRESSURE AND 500 MB HEIGHT FIELDS ARE ENTERED    
C   INTO A 36-DAY CIRCULAR FILE FOR SUBSEQUENT VERIFICATION.            
C                                                                       
C PROGRAM HISTORY LOG:                                                  
C   YYYY-MM-DD  KIRBY            ORIGINAL AUTHOR                               
C   1986-11-25  ALLARD           EXTENDED TO 144 HOURS                         
C   1988-06-13  FARLEY           REPLACED XDAM I/O WITH VSAM I/O               
C   1989-11-28  BOSTELMAN        MADE CHANGES TO CONVERT TO FORTRAN 77         
C   1997-02-17  PAN              WROTE CRAY VERSION WITH GRIB INPUT 77         
C   1998-08-24  KRISHNA KUMAR    CONVERTED TO F90 & MADE Y2K COMPLIANT
C   1999-08-25  KRISHNA KUMAR    MODIFIED FOR IBM RS/6000 SP SYSTEM
C   2013-01-17  BOI VUONG        CHANGED VARIABLE ENVVAR TO CHARACTER*6
C                                                                       
C USAGE:                                                                
C   INPUT FILES:                                                        
C     fort.11  -  UKMET 2.5 degree GRIB forecast file
C     fort.31  -  Index file for fort.11
C                                                                       
C   OUTPUT FILES:                                                       
C     fort.51     -  GRIB file of additional field of eta500 and
c                    1000 mb height field.
C                                                                       
C   EXIT STATES:                                                        
C     COND = 0  SUCCESSFUL RUN                                          
C     COND = 1  TROUBLE READING INPUT FIELDS                            
C     COND = 2  TROUBLE WRITING OUTPUT FIELDS                           
C                                                                       
C   THE FOLLOWING REFER TO PRINTED ERROR MESSAGES ON FT06:              
C                                                                       
C                 II  = 4  AN UNAVAILABLE MAP TYPE WAS SPECIFIED IN     
C                          LABEL(5)--THE FIFTH WORD OF THE 12 WORD      
C                          LABEL ARRAY.                                 
C                                                                       
C                                                                       
C REMARKS:  IF JOB IS OPERATIONAL, NO GRID PRINTING IS DONE.            
C             IF PROCESSING IS INCOMPLETE WHEN READING OR WRITING,      
C             A MESSAGE IS PRINTED, 'NSTOP' IS SET AND THAT FIELD       
C             IS SKIPPED.                                               
C                                                                       
C ATTRIBUTES:                                                           
C   LANGUAGE: FORTRAN 90                                                
C   MACHINE:  IBM
C                                                                       
C$$$                                                                    
C                                                                       
      parameter(im=144,jm=73,ijm=im*jm)
      integer kpds(100), kgds(25)
      integer jpds(100), jgds(25)
      logical lbms(im,jm)
      real pmsl(im,jm), z500(im,jm)
      real eta(im,jm), z1000(im,jm)
ckumar
      character*80 gribfile,gribixfile,gribfileo
      character*2 clugrb,clugrbix,clugrbo
      character*6 envvar
c     bacio takes default (4-byte) integers, while this program is
c     compiled with 8-byte default integers (-i8).
      integer(kind=4) lu4,lui4,luo4,iret1,iret2,iret3
ckumar
C
C
C *** INITIALIZATION SECTION.****************************************
C
      CALL W3TAGB('UKAUXFLD',1999,0242,0082,'NP12')                                  

      lskip = -1
      do jj = 1, 100
        jpds(jj) = -1
      enddo
      do jj = 1, 20
        jgds(jj) = -1
      enddo
      lu = 11
      lui = 31
      luo = 51
c
c*** kumar opening GRIB files here
c
      write(clugrb,fmt='(i2)')lu
      write(clugrbix,fmt='(i2)')lui
      write(clugrbo,fmt='(i2)')luo
c
      envvar='FORT  '
      write(envvar(5:6),fmt='(I2)')lu
      call getenv(envvar,gribfile)
      write(envvar(5:6),fmt='(I2)')lui
      call getenv(envvar,gribixfile)
      write(envvar(5:6),fmt='(I2)')luo
      call getenv(envvar,gribfileo)
      print*,'grib files opened  ',gribfile,' ',gribixfile,' ',gribfileo
c
      lu4 = lu
      lui4 = lui
      luo4 = luo
      call baopen(lu4,gribfile,iret1)
      call baopen(lui4,gribixfile,iret2)
      call baopen(luo4,gribfileo,iret3)
      print*,'iret1,iret2,iret3  ',iret1,iret2,iret3
c
c*** kumar
c
      do kk = 5, 7
        ifhr = (kk-1) * 24
c  read in pmsl
        jpds(5) = 2
        jpds(6) = 102
        jpds(7) = 0
        jpds(14) = ifhr
c
c Read in and unpack grid data field  
c
        call getgb(lu,lui,ijm,-1,jpds,jgds,ndata,
     &  lskip,kpds,kgds,lbms,pmsl,iret)
        print *, '### iret =', iret
c  convert to mb
        do j = 1, jm
          do i = 1, im
            pmsl(i,j) = pmsl(i,j) * .01
          enddo
        enddo
c  read in z500
        jpds(5) = 7
        jpds(6) = 100
        jpds(7) = 500
        jpds(14) = ifhr
        call getgb(lu,lui,ijm,-1,jpds,jgds,ndata,
     &  lskip,kpds,kgds,lbms,z500,iret)
        print *, '*** iret =', iret
c  compute geostrophic vorticity
        call gvort(z500,eta,im,jm)
ckumar       do j = 1, 20
ckumar         print 6000, (eta(i,j),i=1,10)
ckumar       enddo
ckumar6000   format(1p10e12.4)
c  convert to 1000 mb z
        call pmsl2z(pmsl,z500,z1000,im,jm)
        kpds22 = kpds(22)
c  make grib file
        kpds(5) = 41
        kpds(6) = 100
        kpds(7) = 500
        kpds(22) = 5
        call putgb(luo,ijm,kpds,kgds,lbms,eta,iret)
        print *, '@@@ iret =', iret
        kpds(5) = 7
        kpds(6) = 100
        kpds(7) = 1000
        kpds(22) = kpds22
        call putgb(luo,ijm,kpds,kgds,lbms,z1000,iret)
        print *, '$$$ iret =', iret
      enddo
      CALL W3TAGE('UKAUXFLD') 

      end
      subroutine gvort(z500,eta,im,jm)
c
c  This routine calculates geostrophic vorticity from the height field
c  The grid is assumed to be global and goes from north pole to south
c  pole. Only 20N - 70N will be filled.
c
      dimension z500(im,jm), eta(im,jm)
      radconv = 3.1415926535898 / 180.
      omega2 = 2. * 7.292e-5
      g = 9.81
c  get grid size
      dlat = 180. / float(jm - 1)
c  get grid distance
      dy = 6.3712e6 * dlat * radconv
      dy2 = dy * dy
      sinlim = .34202
      flim = omega2 * sinlim
c  pre-set earth vorticity
      do j = 1, jm
        xlat = (90. - (j-1) * dlat) * radconv
        sinlat = sin(xlat)
        do i = 1, im
          eta(i,j) = omega2 * sinlat
        enddo
      enddo
c  calculate geostrophic vorticity for latitudes for which sin(lat) >sin
      do j = 2, jm 
        xlat = (90. - (j-1) * dlat) * radconv
        sinlat = sin(xlat)
        if(sinlat.gt.sinlim) then
          dx = dy * cos(xlat)
          dx2 = dx * dx
          f = omega2 * sinlat
          gof = g / f
          i = 1
          im1 = im
          eta(i,j) = gof * ((z500(i+1,j)+z500(im1,j)-2.*z500(i,j))/dx2
     &                    + (z500(i,j+1)+z500(i,j-1)-2.*z500(i,j))/dy2)
     &                    + eta(i,j)
          do i = 2, im - 1
          eta(i,j) = gof * ((z500(i+1,j)+z500(i-1,j)-2.*z500(i,j))/dx2
     &                    + (z500(i,j+1)+z500(i,j-1)-2.*z500(i,j))/dy2)
     &                    + eta(i,j)
          enddo
          i = im
          ip1 = 1
          eta(i,j) = gof * ((z500(ip1,j)+z500(i-1,j)-2.*z500(i,j))/dx2
     &                    + (z500(i,j+1)+z500(i,j-1)-2.*z500(i,j))/dy2)
     &                    + eta(i,j)
        else
c  for grid south of limit, set eta to constant
          do i = 1, im
            eta(i,j) = omega2 * sinlim
          enddo
        endif
      enddo
c  for north pole, set eta to the average of the next latitude loop
      j70 = 20. / dlat + 1.5
      j70 = max(j70,2)
      j = j70
      etaavg = 0.
      do i = 1, im
        etaavg = etaavg + eta(i,j)
      enddo
      etaavg = etaavg / float(im)
      do j = 1, j70 - 1
        do i = 1, im
          eta(i,j) = etaavg
        enddo
      enddo
      return
      end
      subroutine pmsl2z(pmsl,z500,z1000,im,jm)
      dimension pmsl(im,jm), z500(im,jm), z1000(im,jm)
c  this routine estimates a z1000 from pmsl (mb) and z500(m)
      do j = 1, jm
        do i = 1, im
          z1000(i,j) = z500(i,j) * (log(pmsl(i,j)) - 6.907755)
     &                           / (log(pmsl(i,j)) - 6.259184)
        enddo
      enddo
      return
      end
