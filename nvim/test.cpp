#include <iostream>
#include <unordered_map>
using namespace std;

int main() {
    int n, k, a;
    cin >> n >> k;
    unordered_map<int, int> freq;

    for (int i = 0; i < n; i++) {
        cin >> a; 
        freq[a]++;
    }

    int res = 0;
    for (auto [x, fx] : freq) {
        int complement = k - x;
        if (complement > x || freq[complement] == 0) break;
        
        if (x < complement) {
            res += fx * freq[complement]; 
        }
        else {
            res += fx * (fx - 1) / 2;
        }
    }

    cout << res << '\n';
}
