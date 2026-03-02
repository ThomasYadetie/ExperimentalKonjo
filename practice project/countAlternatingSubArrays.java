import java.util.HashMap;
import java.util.LinkedList;
import java.util.Map;

public class countAlternatingSubArrays {
    public static void main(String[] args) {
        int[] nums = {1,0,1,0,1,0,1,0,1,0,0,1,0,1,0,1};
        System.out.println(count(nums));
    }

    public static int count(int[] nums) {
        int n = nums.length;
        int count = 0;
        for (int i = 0; i < n; i++) {
            int expected = nums[i];
            for (int j = i; j < n; j++) {
                if (nums[j] == expected) {
                    count++;
                    expected = 1 - expected; // alternate between 0 and 1
                } else {
                    break;
                }
            }
        }
        System.out.println(count);
        return count;
    }

    public static int counr(int[] nums) {
        LinkedList<String> l = new LinkedList<String>();
        for(int i = 0; i < nums.length; i++) {
            l.add(String.valueOf(nums[i]));
            int tempCount = i;
            for(int j = i + 1; j < nums.length; j++) {
                
                if(nums[j] != nums[tempCount]) {
                    
                    String temp = "";
                    if(j ==i+1) {
                        l.add(String.valueOf(nums[i]) + String.valueOf(nums[j]));
                    }
                    else {
                        int tempCount2 = i;
                        while (tempCount2 <= j) {
                            temp = temp + String.valueOf(nums[tempCount2]);
                            tempCount2++;
                        }
                        l.add(temp);

                    }
                    tempCount++;
                }
                else {
                    break;
                }
            }
        }
        System.out.println(l);
        return l.size();
    }
}
