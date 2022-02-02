public class printHello {
    public static void main(String[] args) {

        //[7,1,5,3,6,4]
        int [] data = {9, 8,6,5,4,3,2};

        System.out.println(maxProfit(data));
        
    }
    public static int maxProfit(int[] prices) {
        int start = 0;
        int last = prices.length -1;
        int currProfit = 0;
        while(start != last) {
            if(prices[start] < prices[last]) {
                int temp = prices[last] - prices[start];
                if(currProfit < temp) {
                    currProfit = temp;
                }   
                last --;           
            }
            else {
                start++;
                last--;
            }
        }


        return currProfit;
        
    }
}