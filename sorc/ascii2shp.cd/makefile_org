SHELL = /bin/sh

prefix = /usr/local
exec_prefix = ${prefix}
bindir = ${exec_prefix}/bin
srcdir = .
includedir = ${prefix}/include
libdir = ${exec_prefix}/lib
top_srcdir = .

CC = gcc

EXEEXT=
CFLAGS=-g -O2
SHPLIB = -L$(top_srcdir)/arcview2 -l shp
SHPEXTLIB = -L$(top_srcdir)/arcview1 -lshapext
EMAPFLIB = 
PLOTLIB = 

INCLUDES = -I$(top_srcdir) -I $(top_srcdir)/arcview1 -I $(top_srcdir)/arcview2
PLOTINCLUDES = @PLOTINCLUDES@
MAPFINCLUDES = @MAPFINCLUDES@

all: acview1 acview2

acview1: acview2
	cd arcview1;make

acview2:
	cd arcview2;make

.c.o:
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) -c $<

arcview2/libshp.a : acview2

arcview1/libshapext.a : acview1

shapeuidraw.o: shapeuidraw.c
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) -c $?

arrayutil.o: arrayutil.c
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) -c $?

shapecmap.o: shapecmap.c
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) -c $?

shapcmptst: shapcmptst.c shapecmap.o
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) -o $@ shapcmptst.c shapecmap.o $(SHPLIB) $(EMAPFLIB)

shapeplot : shapeplot.c shapecmap.o arcview1/libshapext.a adtstring.o
	$(CC) $(CFLAGS) $(INCLUDES) $(MAPFINCLUDES) $(PLOTINCLUDES) -o $@ shapeplot.c adtstring.o shapecmap.o -L ${libdir} -L./arcview1 -lshapext $(SHPLIB) $(EMAPFLIB) $(PLOTLIB) -lm

arlmap2shp: arlmap2shp.c arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ arlmap2shp.c $(LIBDIR) $(SHPLIB) -L./arcview1 -lshapext 

shapecmap: shapecmap.c arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ shapecmap.c $(LIBDIR) $(SHPLIB) $(SHPEXTLIB)

shapematch: shapematch.c arrayutil.o arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ arrayutil.o shapematch.c $(LIBDIR) $(SHPEXTLIB) $(SHPLIB) -lm

shapeunion: shapeunion.c shapeuidraw.o arrayutil.o arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ shapeuidraw.o arrayutil.o shapeunion.c $(LIBDIR) $(SHPEXTLIB) $(SHPLIB) -lm

shapematch2: shapematch2.c shapeuidraw.o arrayutil.o arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ shapeuidraw.o arrayutil.o shapematch2.c $(LIBDIR) $(SHPEXTLIB) $(SHPLIB) -lm

shapesplit: shapesplit.c arrayutil.o arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ arrayutil.o shapesplit.c $(LIBDIR) $(SHPEXTLIB) $(SHPLIB) -lm

shapecat: shapecat.c arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o $@ shapecat.c $(LIBDIR) $(SHPEXTLIB) $(SHPLIB) -lm

dbf2csv: dbf2csv.c arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o dbf2csv dbf2csv.c $(SHPEXTLIB)  $(SHPLIB)

shaperead: shaperead.c  arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o shaperead shaperead.c $(SHPEXTLIB)  $(SHPLIB) -lm

shapeData: shapeData.c  arcview2/libshp.a arcview1/libshapext.a
	$(CC) $(CFLAGS) $(INCLUDES) -o shapeData shapeData.c $(SHPEXTLIB) $(SHPLIB)

clean:
	cd arcview2;make clean;cd ../arcview1;make clean
	rm -f libshp.a ascii2shp$(EXEEXT) shapeplot$(EXEEXT)
	rm -f shapecmap$(EXEEXT) shaperead$(EXEEXT) arlmap2shp$(EXEEXT)
	rm -f dbf2csv$(EXEEXT) shapesplit$(EXEEXT) shapeData$(EXEEXT)
	rm -f *.o shapcmptst$(EXEEXT) shapematch$(EXEEXT) 
	rm -f libshapext.a

distclean: clean
	cd arcview2;make distclean;cd ../arcview1;make distclean
	rm -f Makefile config.cache config.status config.log config.h
	rm -Rf autom4te.cache
