builtin(include,m4source/dirsearch.m4)

AC_DEFUN(AT_HAVE_UCHAR, [
  AC_MSG_CHECKING([if uchar defined])
  AC_TRY_COMPILE( [#include <sys/types.h>],
    [uchar a],
   at_have_uchar=yes ,
   at_have_uchar=no )
   case ${at_have_uchar} in
   yes)
    AC_DEFINE(HAVE_UCHAR)
  ;;
   no)
    AC_DEFINE(HAVE_NO_UCHAR)
   ;;
  esac
 AC_MSG_RESULT( [discovered ${at_have_uchar} ] )
])
AC_DEFUN(AT_HAVE_INT32, [
  AC_MSG_CHECKING([if int32 defined])
  AC_TRY_COMPILE( [#include <sys/types.h>],
    [int32 a],
   at_have_int32=yes ,
   at_have_int32=no )
   case ${at_have_int32} in
   yes)
    AC_DEFINE(HAVE_INT32)
  ;;
   no)
    AC_DEFINE(HAVE_NO_INT32)
   ;;
  esac
 AC_MSG_RESULT( [discovered ${at_have_int32} ] )
])

