# AT_DIR_SEARCH ( filetofind,path)
AC_DEFUN([AT_DIR_SEARCH],
[ at_to_find=$1
  at_path=$2
  at_found_in=""
  for at_i in ${at_path}
  do
    if test "x${at_found_in}" = "x" && test -d ${at_i} && test -f ${at_i}/${at_to_find}
    then
      at_found_in=${at_i}
    fi
  done
])

AC_DEFUN([AT_FIND_INCLUDE],
[
AC_MSG_CHECKING([for $1 include])
at_needed="$1.h"
at_search_dirs="/usr/include /usr/local/include ${top_srcdir} /usr/include/* /usr/local/include/*"
AT_DIR_SEARCH([${at_needed}],["${at_search_dirs}"])
  if test "x${at_found_in}" = "x"
  then
    AC_MSG_ERROR([${at_needed} not found in these paths: ${at_search_dirs}])
  else
    at_include_flag="-I${at_found_in}"
    AC_MSG_RESULT([found in ${at_found_in}])
  fi
])
