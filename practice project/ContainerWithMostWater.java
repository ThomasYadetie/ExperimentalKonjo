public class ContainerWithMostWater {
    public static void main(String[] args) {
        int[] test = {1,8,6,2,5,4,8,3,7};
        System.out.println(maxArea(test));
    }
    public static int maxArea(int[] height) {

/*
        int maxarea = 0, l = 0, r = height.length - 1;
        while (l < r) {
            maxarea = Math.max(maxarea, Math.min(height[l], height[r]) * (r - l));
            if (height[l] < height[r])
                l++;
            else
                r--;
        }
        return maxarea;
*/

        int currMax = 0;
        if(height.length <2){
            return currMax;
        }
        for(int curr = 0; curr < height.length; curr++) {
            for(int i = curr+1; i < height.length; i++) {
                int temp = Math.min(height[i], height[curr]) * (i - curr);
                currMax = Math.max(currMax, temp);
            }    
        }
        return currMax;
    }
}
