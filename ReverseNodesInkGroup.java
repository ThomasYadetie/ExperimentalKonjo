import java.util.Stack;

public class ReverseNodesInkGroup {
    public static void main(String[] args) {
        ListNode testData = new ListNode(0);
        ListNode curr = testData;
        curr.next = new ListNode(1);
        curr = curr.next;
        curr.next = new ListNode(2);
        curr = curr.next;
        curr.next = new ListNode(3);
        curr = curr.next;
        curr.next = new ListNode(4);
        curr = curr.next;
        curr.next = new ListNode(5);
        ListNode finalData = reverseKGroup(testData.next, 2);
        while(finalData != null)
        {
            System.out.println(finalData.val);
            finalData = finalData.next;
        }

    }

    public static ListNode reverseKGroup(ListNode head, int k) {
        ListNode retVal = new ListNode(0);
        ListNode curr = retVal;
        Stack<Integer> s = new Stack<>();
        int counter = 0;
        while(head != null)
        {
            s.push(head.val);
            head = head.next;
            counter ++;
            if(counter == k)
            {
                while(!s.isEmpty())
                {
                    curr.next = new ListNode(s.pop());
                    curr= curr.next;
                }
                counter = 0;
            }
        }
        while(!s.isEmpty())
        {
            curr.next = new ListNode(s.pop());
            curr= curr.next;
        }
        return retVal.next;
    }
}
class ListNode {
     int val;
     ListNode next;
     ListNode() {}
     ListNode(int val) { this.val = val; }
     ListNode(int val, ListNode next) { this.val = val; this.next = next; }
 }
 
class Solution {

}