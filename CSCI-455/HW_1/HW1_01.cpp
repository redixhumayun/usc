#include <cassert>
#include <cstdlib>
#include <iostream>
#include <stdexcept>

using namespace std;

double mySqrt(double number) {
  if (number < 0) {
    throw runtime_error("no negative inputs allowed");
  }
  double estimate = 1.0;
  double new_estimate = 0.5 * (estimate + number / estimate);
  int iteration_count = 0;
  while ((abs(estimate - new_estimate) > 0.000001) && iteration_count < 100) {
    estimate = new_estimate;
    new_estimate = 0.5 * (estimate + number / estimate);
    iteration_count += 1;
  }
  if (iteration_count == 100) {
    throw runtime_error("did not converge within 100 iterations");
  }
  return new_estimate;
}

int main() {
  double s = mySqrt(25);
  cout << s << endl;

  assert(abs(mySqrt(25) - 5.0) < 0.001); // passes if ~5.0
  assert(abs(mySqrt(9) - 3.0) < 0.001);  // passes if ~3.0
  assert(abs(mySqrt(1) - 1.0) < 0.001);  // passes if ~1.0
  assert(abs(mySqrt(0) - 0.0) < 0.001);  // passes if ~0.0
}