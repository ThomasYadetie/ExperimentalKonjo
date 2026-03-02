public class XOROfTwoNumbers {
    public static void main(String[] args) {
        int[] nums = {14,70,53,83,49,91,36,80,92,51,66,70};
        System.out.println(findMaximumXOR(nums));
    }
    public static int findMaximumXOR(int[] nums) {

            int currMax = 0;
                for(int i = 0; i<nums.length; i++) {
                    for(int j=i+1; j<nums.length; j++){
                        int a = (nums[i]|nums[j]) - (nums[i]&nums[j]);
                        currMax = Math.max(currMax, a);
                    }
                }
            return currMax;
        }
}
