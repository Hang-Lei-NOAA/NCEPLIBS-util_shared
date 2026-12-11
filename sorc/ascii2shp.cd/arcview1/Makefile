SHELL = /bin/sh

prefix = /usr/local
bindir = ${exec_prefix}/bin
srcdir = .
libdir = ${exec_prefix}/lib
top_srcdir = ..

CC  = gcc

CFLAGS=-g -O2
ARFLAGS=rv
SHPLIB = -L $(top_srcdir)/arcview2 -l shp
CMAPFLIB = -L $(top_srcdir)/../emapf-c -l emapf

INCLUDES = -I $(top_srcdir) -I $(top_srcdir)/arcview1 -I $(top_srcdir)/arcview2
MAPFINCLUDES = -I$(top_srcdir)/../emapf-c

# $Id: Makefile,v 1.5 2000/06/12 13:24:08 jan Exp $

# add -DWITH_STRICMP if you are compiling i.e. with MS VC
# add -DDEBUG if you want lots of debugging infos

prefix = ..
LIB = $(prefix)/arcview2
SHAPEINCL = ${prefix}/arcview2
EXEEXT = 

all: ascii2shp libshapext.a

vector2.o: vector2.c
	$(CC) $(CFLAGS) $(INCLUDES) -c $?

shapext.o: shapext.c
	$(CC) $(CFLAGS) $(INCLUDES) -c $?

libshapext.a: shapext.o vector2.o
	$(AR) $(ARFLAGS) cru $@  shapext.o vector2.o
	cp $@ ..

utils.o: utils.c utils.h
	$(CC) $(CFLAGS) -c utils.c

ascii2shp: ascii2shp.c utils.o vector2.o
	$(CC) $(CFLAGS) -o $@ -I$(SHAPEINCL) $@.c utils.o -L${LIB} -lshp
	mv $@$(EXEEXT) ..

clean:
	rm -f ascii2shp$(EXEEXT) *.o *.a

distclean: clean
	rm -f Makefile config.h config.cache config.log config.status
