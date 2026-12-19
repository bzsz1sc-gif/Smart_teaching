CC = gcc
CFLAGS = -std=c11 -Wall -Wextra -g
ifeq ($(OS),Windows_NT)
WEB_LIBS = -lws2_32
GRADE_LIBS = -lbcrypt
else
WEB_LIBS = -lm
endif
COMMON_SRC = src/common.c src/user.c src/access.c src/course.c src/assignment.c src/grade.c src/message.c
CONSOLE = smart_teaching
WEB = smart_teaching_web
TEST_BIN = test_user

all: $(CONSOLE) $(WEB)

# 控制台版（数据结构核心，控制台菜单）
$(CONSOLE): src/main.c $(COMMON_SRC)
	$(CC) $(CFLAGS) -o $(CONSOLE) src/main.c $(COMMON_SRC) -lm $(GRADE_LIBS)

# 网页版（C 后端 HTTP 服务器 + 网页前端）
$(WEB): src/web_main.c src/webserver.c $(COMMON_SRC)
	$(CC) $(CFLAGS) -o $(WEB) src/web_main.c src/webserver.c $(COMMON_SRC) $(WEB_LIBS) $(GRADE_LIBS)

$(TEST_BIN): tests/test_user.c src/common.c src/user.c src/access.c
	$(CC) $(CFLAGS) -Isrc -o $(TEST_BIN) tests/test_user.c src/common.c src/user.c src/access.c

test: $(TEST_BIN)
	./$(TEST_BIN)

run: $(CONSOLE)
	./$(CONSOLE)

web: $(WEB)
	./$(WEB)

clean:
	rm -f $(CONSOLE) $(WEB) $(TEST_BIN) src/*.o tests/*.o

.PHONY: all test run web clean
