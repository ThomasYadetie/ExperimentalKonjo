public class addLinkedList {
    public static void main(String[] args) {
        ListNode testData = new ListNode(0);
        ListNode testData2 = new ListNode(0);
        ListNode test1 = testData;
        ListNode test2 = testData2;
        test1.next = new ListNode(3);
        test1 = test1.next;
        test1.next = new ListNode(1);
        test1 = test1.next;
        test1.next = new ListNode(5);
        test1 = test1.next;
        test1.next = new ListNode(5);
        test1 = test1.next;
        test1.next = new ListNode(6);
// 31556 + 
// 46749 =
// 772061
        test2.next = new ListNode(4);
        test2 = test2.next;
        test2.next = new ListNode(6);
        test2 = test2.next;
        test2.next = new ListNode(7);
        test2 = test2.next;
        test2.next = new ListNode(4);
        test2 = test2.next;
        test2.next = new ListNode(9);

        ListNode data = addTwoNumbers(testData.next, testData2.next);
        while(data != null) {
            System.out.println(data.val);
            data = data.next;
        }

    }
    public static ListNode addTwoNumbers(ListNode l1, ListNode l2) {
        ListNode retValue = new ListNode(0);
        ListNode head = retValue;
        int carry = 0;
        while (l1 != null && l2 != null)
        {
            int val = l1.val + l2.val + carry;
            if(val > 9)
            {
                carry = val/10;
                head.next = new ListNode(val%10);
                head = head.next;

            } else {
                head.next = new ListNode(val);
                head = head.next;
                carry = 0;
            }
            l1 = l1.next;
            l2 =l2.next;
        }
        if(l1 != null) {
            while(l1 != null)
            {
                head.next = new ListNode(l1.val);
                l1 = l1.next;
                head = head.next;
            }

        }
        if(l2 != null) {
            while(l2 != null)
            {
                head.next = new ListNode(l2.val);
                l2 = l2.next;
                head = head.next;
            }
        }
        if(carry > 0)
        {
            head.next = new ListNode(carry);
        }
        return retValue.next;
    }
}

class ListNode {
    int val;
    ListNode next;
    ListNode() {}
    ListNode(int val) { this.val = val; }
    ListNode(int val, ListNode next) { this.val = val; this.next = next; }
}