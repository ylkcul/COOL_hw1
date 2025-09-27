(*
    Queue.cl
    一个用COOL语言实现的通用队列数据结构.
    这个队列可以存储任何继承自Object的类型的元素
    但为了简便, 主要关注Int和String
*)

(*
    QueueNode 类
    代表队列中的一个节点, 它包含一个数据项和指向下一个节点的指针(next).
    这是一个典型的链表节点实现.
*)
class QueueNode inherits Object {
    item: Object;           -- 节点存储的数据, 类型为Object使其通用
    next: QueueNode;        -- 指向队列中的下一个节点

    -- 初始化节点
    init(i: Object, n: QueueNode): QueueNode {
        {
            item <- i;
            next <- n;
            self;
        }
    };

    -- 返回节点的数据
    getItem(): Object {
        item
    };

    -- 返回下一个节点
    getNext(): QueueNode {
        next
    };

    -- 设置节点的next
    setNext(n: QueueNode): QueueNode {
        {
            next <- n;
            self;
        }
    };
};

(*
    Queue类
    实现了队列的核心功能, 内部使用QueueNode构成的链表来存储数据.
    队头由属性  front'表示, 队尾由属性'rear'表示.
*)
class Queue inherits IO {
    front: QueueNode;        -- 指向队头的节点, 如果队列为空, 则为void
    rear: QueueNode;        -- 指向队尾的节点, 如果队列为空, 则为void

    -- isEmpty(): 检查队列是否为空
    --  front 和 rear 为 void, 则说明队列里没有节点
    isEmpty(): Bool {
        isvoid  front
    };

    -- enqueue(item): 将一个元素加入队尾
    (*
        创建一个新节点
        判断队列是否为空
        若为空,     front 和 rear 均设置为这个新节点
        若不为空, 则将rear 节点的next设置为这个新节点, 然后将更新rear 为这个新节点
    *)
    enqueue(item: Object): SELF_TYPE {
        {
            let nullPointer: QueueNode in
                let new_node: QueueNode <- (new QueueNode).init(item, nullPointer) in
                    if isEmpty() then
                        {
                            front <- new_node;
                            rear <- new_node;
                        }
                    else
                        {
                            rear.setNext(new_node);
                            rear <- new_node;
                        }
                    fi;
            self;
        }
    };

    -- dequeue(): 移除并返回队首元素. 如果队列为空, 应特殊处理
    (*
        先判断队列是否是空队列
        若为空队列则报错并中止程序
        否则记录队首元素并  front更新  front.next, 最后返回记录的队首元素
    *)
    dequeue(): Object {
        if isEmpty() then
            {
                out_string("Error: 从一个空队列中出队\n");
                abort();
                new Object;         -- abort()会中止程序, 这行是为了让类型检查器满意
            }
        else
            let item_to_return: Object <-   front.getItem() in
                {
                    front <- front.getNext();
                    -- 若队列中仅有一个元素, 出队后front 指向 void, rear 指向原节点
                    -- 此时应将 rear 同步设置为 void
                    if isvoid front then    
                        rear <- front
                    else
                        rear <- rear
                    fi;
                    item_to_return;
                }
        fi
    };

    -- front(): 返回队首元素, 但不移除它
    -- 如果队列为空, 则中止程序并报错
    front(): Object {
        if isEmpty() then
            {
                out_string("Error: 从空队列中取头节点\n");
                abort();
                new Object;         -- abort()会中止程序, 这行是为了让类型检查器满意
            }
        else
            front.getItem()
        fi
    };

    -- print(): 打印队列内所有元素
    -- 使用一个循环遍历所有节点, 并根据类型打印
    print(): SELF_TYPE {
        {
            if isEmpty() then
                out_string("Queue is empty.\n")
            else
                {
                    out_string("---- front of Queue ---- \n");
                    let current: QueueNode <-   front in
                        -- 使用循环遍历链表
                        while not (isvoid current) loop
                            {
                                -- 使用case语句判断元素的具体类型, 并调用合适的输出方法
                                case current.getItem() of
                                    s: String => { out_string(s); out_string("\n"); };
                                    i: Int => { out_int(i); out_string("\n"); };
                                    o: Object => out_string("Unprintable Object\n");
                                esac;
                                current <- current.getNext();
                            }
                        pool;
                        out_string("---- rear of Queue ----\n");
                }
            fi;
            self;   -- self 作为整个块的返回值, 类型为 SELF_TYPE, 符合方法要求
        }
    };
};

(*
    Main 类
    用于测试实现的Queue
*)
class Main inherits IO {
    main(): Object {
        let my_queue: Queue <- new Queue in
        {
            out_string("=== Queue Tests Start ===\n\n");

            out_string("1) 初始为空检查\n");
            if my_queue.isEmpty() then 
                out_string("Empty: Yes\n")
            else 
                out_string("Empty: No\n") 
            fi;
            out_string("\n");

            out_string("2) 入队 1..5\n");
            my_queue.enqueue(1); my_queue.enqueue(2); my_queue.enqueue(3); my_queue.enqueue(4); my_queue.enqueue(5);
            my_queue.print(); 
            out_string("\n");

            out_string("3) 出队两次并打印返回值\n");
            let d1: Object <- my_queue.dequeue() in
                case d1 of
                    i: Int => { out_int(i); out_string("\n"); };
                    s: String => { out_string(s); out_string("\n"); };
                    o: Object => out_string("Unprintable\n");
                esac;
            let d2: Object <- my_queue.dequeue() in
                case d2 of
                    i: Int => { out_int(i); out_string("\n"); };
                    s: String => { out_string(s); out_string("\n"); };
                    o: Object => out_string("Unprintable\n");
                esac;
            out_string("打印剩余元素:\n");
            my_queue.print();
            out_string("\n");

            out_string("4) 交错入队/出队 (enqueue A,B; dequeue; enqueue C)\n");
            my_queue.enqueue("A"); 
            my_queue.enqueue("B");
            my_queue.print();
            let d3: Object <- my_queue.dequeue() in
                case d3 of
                    s: String => { out_string("Dequeued: "); out_string(s); out_string("\n"); };
                    i: Int => { out_string("Dequeued Int: "); out_int(i); out_string("\n"); };
                    o: Object => out_string("Dequeued Unprintable\n");
                esac;
            my_queue.enqueue("C");
            my_queue.print();
            out_string("\n");

            out_string("5) 混合类型与不可打印对象\n");
            my_queue.enqueue("end"); 
            my_queue.enqueue(999);
            my_queue.enqueue(new Object);
            my_queue.print(); 
            out_string("\n");

            out_string("6) 批量入队 10..1\n");
            let i: Int <- 10 in
                    while 0 < i loop
                        {
                            my_queue.enqueue(i);
                            i <- i - 1;
                        }
                    pool;
            my_queue.print();
            out_string("\n");

            out_string("=== Queue Tests End ===\n");
            new Object;
        }
    };
};