BOOK_DIR ?= books/self-publishing

all:
	./scripts/build.sh $(BOOK_DIR)

clean:
	rm -rf $(BOOK_DIR)/output/*

.PHONY: all clean
