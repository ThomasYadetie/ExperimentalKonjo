import java.util.Arrays;

public class SumCloseToZero {
    public static void main(String[] args) {
        int arr[] = {1, 60, -10, 70, -80, 85};
        System.out.println(findTheNumber(arr));
    }
    public static String findTheNumber(int[] list) {
        int currMin  = Integer.MAX_VALUE;
        int start = 0;
        int end = list.length-1;
        Arrays.sort(list);
        System.out.println(list);
        while(start < end) {
            int sum = list[start] + list[end];
            int sumv = Math.abs(0 - sum);
            int currV = Math.abs(0 - currMin);
            
            currMin = Math.min(currV, sumv);
            if(sum > 0) {
                end--;
            } else if(sum < 0) {
                start ++;
            } else {
                break;
            }
            
        }
        return "" + ("Index-1 " + start + " Index-2 " + end + " Sum " + currMin);
    }
}