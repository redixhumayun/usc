#include <cassert>
#include <fstream>
#include <iostream>
#include <stdexcept>

#include "HW2_Q2.h"

using namespace std;

array2D::array2D(int xResolution, int yResolution) {
  assert(xResolution > 0 && yResolution > 0);
  this->xRes = xResolution;
  this->yRes = yResolution;
  this->xtable = new float *[yResolution];
  for (int i = 0; i < yResolution; i++) {
    this->xtable[i] = new float[xResolution];
  }
}

void array2D::getSize(int &xResolution, int &yResolution) {
  xResolution = this->xRes;
  yResolution = this->yRes;
}

void array2D::setValue(int x, int y, float value) {
  assert(x >= 0 && x < xRes);
  assert(y >= 0 && y < yRes);
  this->xtable[y][x] = value;
}

float array2D::getValue(int x, int y) {
  assert(x >= 0 && x < xRes);
  assert(y >= 0 && y < yRes);
  return this->xtable[y][x];
}

array2D::~array2D() {
  for (int i = 0; i < this->yRes; i++) {
    delete[] this->xtable[i];
  }
  delete[] this->xtable;
}

PGMImage::PGMImage(int xResolution, int yResolution, const string &fileName)
    : array2D(xResolution, yResolution) {
  this->filename = fileName;
}

void PGMImage::getResolution(int &xResolution, int &yResolution) {
  xResolution = this->xRes;
  yResolution = this->yRes;
}

void PGMImage::setPixel(int x, int y, float value) {
  array2D::setValue(x, y, value);
}

float PGMImage::getPixel(int x, int y) { return array2D::getValue(x, y); }

void PGMImage::writeFile() {
  ofstream out(this->filename);
  if (!out) {
    throw runtime_error("error opening output stream");
  }

  out << "P2\n";
  out << this->xRes << " " << this->yRes << "\n";
  out << "255\n";

  for (int i = 0; i < this->yRes; i++) {
    for (int j = 0; j < this->xRes; j++) {
      out << this->xtable[i][j] << " ";
    }
    out << "\n";
  }
}

int main() {
  PGMImage pgmImage = PGMImage(320, 240, "test.pgm");
  int xRes, yRes;
  pgmImage.getResolution(xRes, yRes);
  for (int i = 0; i < yRes; i++) {
    for (int j = 0; j < xRes; j++) {
      pgmImage.setPixel(j, i, 100);
    }
  }
  for (int i = 0; i < yRes; i++) {
    for (int j = 0; j < xRes; j++) {
      cout << pgmImage.getPixel(j, i) << " ";
    }
    cout << endl;
  }
  pgmImage.writeFile();
}
