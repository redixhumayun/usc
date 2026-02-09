#include <cassert>
#include <cmath>
#include <iostream>
#include <random>
#include <vector>

using namespace std;

void print_stars(const vector<int> &buckets, int numbers_to_generate) {
  for (const int &x : buckets) {
    int n_asterisks = floor(100.0 * x / numbers_to_generate);
    for (int i = 0; i < n_asterisks; i++) {
      cout << "*";
    }
    cout << endl;
  }
}

vector<int> generate_uniform_dist(int numbers_to_generate) {
  random_device rd;
  mt19937 gen(rd());
  uniform_real_distribution<double> real_dist(0, 1);
  vector<int> buckets(10);

  for (int i = 0; i < numbers_to_generate; i++) {
    double d = real_dist(gen);
    int bin = floor(d * 10);
    assert(bin >= 0 && bin < 11); //  allow for 10 to be generated
    if (bin == 10) {
      buckets[bin - 1] += 1;
    } else {
      buckets[bin] += 1;
    }
  }
  return buckets;
}

vector<int> generate_triangle_dist(int numbers_to_generate) {
  random_device rd;
  mt19937 gen(rd());
  uniform_real_distribution<double> real_dist(0, 1);
  vector<int> buckets(10);

  for (int i = 0; i < numbers_to_generate; i++) {
    double d1 = real_dist(gen);
    double d2 = real_dist(gen);
    double d = 0.5 * (d1 + d2);
    int bin = floor(d * 10);
    assert(bin >= 0 && bin < 11); // allow for 10 to be generated
    if (bin == 10) {
      buckets[bin - 1] += 1;
    } else {
      buckets[bin] += 1;
    }
  }
  return buckets;
}

int main() {
  int numbers_to_generate = 100000;
  vector<int> uniform_dist_buckets = generate_uniform_dist(numbers_to_generate);
  vector<int> triangular_dist_buckets =
      generate_triangle_dist(numbers_to_generate);
  int total = 0;
  for (const int &x : uniform_dist_buckets) {
    total += x;
  }
  assert(total == numbers_to_generate);
  total = 0;
  for (const int &x : triangular_dist_buckets) {
    total += x;
  }
  assert(total == numbers_to_generate);
  print_stars(uniform_dist_buckets, numbers_to_generate);
  print_stars(triangular_dist_buckets, numbers_to_generate);
}