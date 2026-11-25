/************************************************************************
**
** NAME:        gameoflife.c
**
** DESCRIPTION: CS61C Fall 2020 Project 1
**
** AUTHOR:      Justin Yokota - Starter Code
**				YOUR NAME HERE
**
**
** DATE:        2020-08-23
**
**************************************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <inttypes.h>
#include "imageloader.h"

//Determines what color the cell at the given row/col should be. This function allocates space for a new Color.
//Note that you will need to read the eight neighbors of the cell in question. The grid "wraps", so we treat the top row as adjacent to the bottom row
//and the left column as adjacent to the right column.
Color *evaluateOneCell(Image *image, int row, int col, uint32_t rule)
{
	//YOUR CODE HERE
	if (image == NULL) {
		return NULL;
	}

	Color *new_color = malloc(sizeof(Color));
	if (new_color == NULL) {
		return NULL;
	}

	uint32_t rows = image->rows;
	uint32_t cols = image->cols;

  uint32_t B_mask = rule & 0x1FFu;
	uint32_t S_mask = (rule >> 9) & 0x1FFu;

  Color *center = &image->image[row][col];
  uint32_t cur = ((uint32_t)center->R << 16)
               | ((uint32_t)center->G << 8)
               |  (uint32_t)center->B;

  uint32_t result = 0;

  for (int bit = 0; bit < 24; bit++) {
    int count = 0;

    for (int di = -1; di <= 1; di++) {
    	for (int dj = -1; dj <= 1; dj++) {
        if (di == 0 && dj == 0) continue;

          int r = ((row + di) % (int)rows + (int)rows) % (int)rows;
          int c = ((col + dj) % (int)cols + (int)cols) % (int)cols;

          Color *n = &image->image[r][c];
        	uint32_t v = ((uint32_t)n->R << 16)
                     | ((uint32_t)n->G << 8)
                     |  (uint32_t)n->B;

          if ((v >> bit) & 1u) count++;
      }
    }

    int cur_bit = (cur >> bit) & 1u;
    int new_bit = cur_bit ? ((S_mask >> count) & 1u)
                          : ((B_mask >> count) & 1u);

    result |= (uint32_t)new_bit << bit;
  }

  new_color->R = (result >> 16) & 0xFFu;
  new_color->G = (result >> 8)  & 0xFFu;
  new_color->B =  result        & 0xFFu;

  return new_color;
}

//The main body of Life; given an image and a rule, computes one iteration of the Game of Life.
//You should be able to copy most of this from steganography.c
Image *life(Image *image, uint32_t rule)
{
	//YOUR CODE HERE
	Image *new_image = malloc(sizeof(Image));
	if (new_image == NULL) { 
		return NULL;
	}

	uint32_t rows = image->rows;
	uint32_t cols = image->cols;
	new_image->rows = rows;
	new_image->cols = cols;

	new_image->image = malloc(sizeof(Color *) * rows);
	if (new_image->image == NULL) {
    free(new_image);
    return NULL;
  }

	Color *color_tmp;

	for (size_t i = 0; i < image->rows; i++){
		new_image->image[i] = malloc(sizeof(Color) * cols);
		if (new_image->image[i] == NULL) {
      for (size_t k = 0; k < i; k++) free(new_image->image[k]);
      free(new_image->image);
      free(new_image);
      return NULL;
    }

		for (size_t j = 0; j < image->cols; j++){
			color_tmp = evaluateOneCell(image, i, j, rule);
			if (color_tmp == NULL) {
    		for (size_t k = 0; k <= i; k++) free(new_image->image[k]);
    		free(new_image->image);
    		free(new_image);
    		return NULL;
			}
			
			new_image->image[i][j] = *color_tmp;
			free(color_tmp);
		}
	}

	return new_image;
}

/*
Loads a .ppm from a file, computes the next iteration of the game of life, then prints to stdout the new image.

argc stores the number of arguments.
argv stores a list of arguments. Here is the expected input:
argv[0] will store the name of the program (this happens automatically).
argv[1] should contain a filename, containing a .ppm.
argv[2] should contain a hexadecimal number (such as 0x1808). Note that this will be a string.
You may find the function strtol useful for this conversion.
If the input is not correct, a malloc fails, or any other error occurs, you should exit with code -1.
Otherwise, you should return from main with code 0.
Make sure to free all memory before returning!

You may find it useful to copy the code from steganography.c, to start.
*/
int main(int argc, char **argv)
{
	//YOUR CODE HERE
	Image *image, *new_image;
	uint32_t rule;
	char *filename;

	if (argc != 3) {
		printf("usage: %s filename rule\n",argv[0]);
		printf("filename is an ASCII PPM file (type P3) with maximum value 255.\n");
		printf("rule is a hex number beginning with 0x; Life is 0x1808.\n");
		exit(-1);
	}
	filename = argv[1];

	char *end;
	rule = strtol(argv[2], &end, 16);

	image = readData(filename);
	if (image == NULL) {
    exit(-1);
	}
	new_image = life(image, rule);
	if (new_image == NULL) {
		freeImage(image);
		exit(-1);
	}
	writeData(new_image);
	freeImage(image);
	freeImage(new_image);
}
