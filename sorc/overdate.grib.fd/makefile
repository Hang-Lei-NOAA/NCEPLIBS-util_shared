LIBS =    ${W3NCO_LIB4} ${BACIO_LIB4}
OBJS=     overdate.grib.o
overdate.grib:	overdate.grib.f
	ifort -o overdate.grib overdate.grib.f $(LIBS)
clean:
	-rm -f $(OBJS)
