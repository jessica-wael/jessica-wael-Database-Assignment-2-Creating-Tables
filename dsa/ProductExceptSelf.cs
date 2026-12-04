
using System;

class ProductExceptSelf
{
    static void Main()
    {
        int[] nums = { 1, 2, 3, 4 };

        Solution solution = new Solution();

        Console.WriteLine("5.1 Result:");
        Console.WriteLine(string.Join(", ", solution.ProductExceptSelf(nums)));

        Console.WriteLine("5.2 Result:");
        Console.WriteLine(string.Join(", ", solution.ProductExceptSelfO1(nums)));
    }
}

public class Solution
{
    // 5.1 Time: O(n) Space: O(n)
    public int[] ProductExceptSelf(int[] nums)
    {
        int n = nums.Length;
        int[] prefix = new int[n];
        int[] suffix = new int[n];
        int[] answer = new int[n];

        prefix[0] = 1;

        for (int i = 1; i < n; i++)
            prefix[i] = prefix[i - 1] * nums[i - 1];

        suffix[n - 1] = 1;

        for (int i = n - 2; i >= 0; i--)
            suffix[i] = suffix[i + 1] * nums[i + 1];

        for (int i = 0; i < n; i++)
            answer[i] = prefix[i] * suffix[i];

        return answer;
    }

    // 5.2 Time: O(n) Space: O(1)
    public int[] ProductExceptSelfO1(int[] nums)
    {
        int n = nums.Length;
        int[] answer = new int[n];

        answer[0] = 1;

        for (int i = 1; i < n; i++)
            answer[i] = answer[i - 1] * nums[i - 1];

        int suffix = 1;

        for (int i = n - 1; i >= 0; i--)
        {
            answer[i] *= suffix;
            suffix *= nums[i];
        }

        return answer;
    }
}
