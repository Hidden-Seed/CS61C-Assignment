/************************************************************************
**
** NAME:        imageloader.c
**
** DESCRIPTION: CS61C Fall 2020 Project 1
**
** AUTHOR:      Dan Garcia  -  University of California at Berkeley
**              Copyright (C) Dan Garcia, 2020. All rights reserved.
**              Justin Yokota - Starter Code
**				YOUR NAME HERE
**
**
** DATE:        2020-08-15
**
**************************************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <inttypes.h>
#include <string.h>
#include "imageloader.h"

//Opens a .ppm P3 image file, and constructs an Image object. 
//You may find the function fscanf useful.
//Make sure that you close the file with fclose before returning.
Image *readData(char *filename) 
{
	//YOUR CODE HERE
	FILE *fp = fopen(filename, "r");
	if (fp == NULL)
	{
		return NULL;
	}

	Image *new_image = malloc(sizeof(Image));
	if (new_image == NULL) { fclose(fp); return NULL; }

	char magic[3];
	uint32_t rows, cols, maxval;
	if (fscanf(fp, "%2s %u %u %u", magic, &cols, &rows, &maxval) != 4 ||
    strcmp(magic, "P3") != 0 || maxval != 255) {
    fclose(fp);
    return NULL;
  }

	new_image->rows = rows, new_image->cols = cols;
	new_image->image = malloc(sizeof(Color *) * rows);
	if (new_image->image == NULL) {
    free(new_image);
    fclose(fp);
    return NULL;
  }

	unsigned R, G, B;
	for (size_t i = 0; i < rows; i++){
		new_image->image[i] = malloc(sizeof(Color) * cols);
		if (new_image->image[i] == NULL) {
      for (size_t k = 0; k < i; k++) free(new_image->image[k]);
      free(new_image->image);
      free(new_image);
      fclose(fp);
      return NULL;
    }

		for (size_t j = 0; j < cols; j++)
		{
			fscanf(fp, "%u %u %u", &R, &G, &B);
			new_image->image[i][j].R = (uint8_t)R;
			new_image->image[i][j].G = (uint8_t)G;
			new_image->image[i][j].B = (uint8_t)B;
		}
	}

	fclose(fp);
	return new_image;
}

//Given an image, prints to stdout (e.g. with printf) a .ppm P3 file with the image's data.
void writeData(Image *image)
{
	//YOUR CODE HERE
	uint32_t rows = image->rows, cols = image->cols;
	printf("P3\n");
	printf("%3u %3u\n", rows, cols);
	printf("255\n");

	uint8_t R, G, B;
	for (size_t i = 0; i < rows; i++){
		for (size_t j = 0; j < cols; j++){
			R = image->image[i][j].R;
			G = image->image[i][j].G;
			B = image->image[i][j].B;

			printf("%3u %3u %3u", R, G, B);
			if (j != cols -1)
				printf("   ");
		}
		printf("\n");
	}
}

//Frees an image
void freeImage(Image *image)
{
	//YOUR CODE HERE
	for (size_t i = 0; i < image->rows; i++)
	{
		free(image->image[i]);
	}

	free(image->image);
	free(image);
}