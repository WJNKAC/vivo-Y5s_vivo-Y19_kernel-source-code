
/tmp/kpoc_charger：     文件格式 elf32-littlearm


Disassembly of section .text:

000044fc <get_int_value@@Base-0x3c>:
    44fc:	4668      	mov	r0, sp
    44fe:	f000 b801 	b.w	4504 <get_int_value@@Base-0x34>
    4502:	d4d4      	bmi.n	44ae <get_int_value@@Base-0x8a>
    4504:	b580      	push	{r7, lr}
    4506:	b084      	sub	sp, #16
    4508:	4907      	ldr	r1, [pc, #28]	@ (4528 <get_int_value@@Base-0x10>)
    450a:	4479      	add	r1, pc
    450c:	9103      	str	r1, [sp, #12]
    450e:	4907      	ldr	r1, [pc, #28]	@ (452c <get_int_value@@Base-0xc>)
    4510:	4479      	add	r1, pc
    4512:	9102      	str	r1, [sp, #8]
    4514:	4906      	ldr	r1, [pc, #24]	@ (4530 <get_int_value@@Base-0x8>)
    4516:	4479      	add	r1, pc
    4518:	9101      	str	r1, [sp, #4]
    451a:	4906      	ldr	r1, [pc, #24]	@ (4534 <get_int_value@@Base-0x4>)
    451c:	ab01      	add	r3, sp, #4
    451e:	4479      	add	r1, pc
    4520:	680a      	ldr	r2, [r1, #0]
    4522:	2100      	movs	r1, #0
    4524:	f002 eda4 	blx	7070 <__aeabi_memclr@@Base+0xc8>
    4528:	428e      	cmp	r6, r1
    452a:	0000      	movs	r0, r0
    452c:	4274      	negs	r4, r6
    452e:	0000      	movs	r0, r0
    4530:	4266      	negs	r6, r4
    4532:	0000      	movs	r0, r0
    4534:	464e      	mov	r6, r9
	...

00004538 <get_int_value@@Base>:
    4538:	b510      	push	{r4, lr}
    453a:	b08a      	sub	sp, #40	@ 0x28
    453c:	4669      	mov	r1, sp
    453e:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4542:	460a      	mov	r2, r1
    4544:	f942 0acd 	vst1.64	{d16-d17}, [r2]!
    4548:	f942 0acf 	vst1.64	{d16-d17}, [r2]
    454c:	4a0a      	ldr	r2, [pc, #40]	@ (4578 <get_int_value@@Base+0x40>)
    454e:	447a      	add	r2, pc
    4550:	6814      	ldr	r4, [r2, #0]
    4552:	6822      	ldr	r2, [r4, #0]
    4554:	9209      	str	r2, [sp, #36]	@ 0x24
    4556:	f000 f811 	bl	457c <get_int_value@@Base+0x44>
    455a:	b118      	cbz	r0, 4564 <get_int_value@@Base+0x2c>
    455c:	4668      	mov	r0, sp
    455e:	f002 ed90 	blx	7080 <__aeabi_memclr@@Base+0xd8>
    4562:	e000      	b.n	4566 <get_int_value@@Base+0x2e>
    4564:	2000      	movs	r0, #0
    4566:	6821      	ldr	r1, [r4, #0]
    4568:	9a09      	ldr	r2, [sp, #36]	@ 0x24
    456a:	1a89      	subs	r1, r1, r2
    456c:	d101      	bne.n	4572 <get_int_value@@Base+0x3a>
    456e:	b00a      	add	sp, #40	@ 0x28
    4570:	bd10      	pop	{r4, pc}
    4572:	f002 ed8e 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4576:	bf00      	nop
    4578:	4622      	mov	r2, r4
    457a:	0000      	movs	r0, r0
    457c:	b570      	push	{r4, r5, r6, lr}
    457e:	b318      	cbz	r0, 45c8 <get_int_value@@Base+0x90>
    4580:	460c      	mov	r4, r1
    4582:	2100      	movs	r1, #0
    4584:	2500      	movs	r5, #0
    4586:	f002 ed8c 	blx	70a0 <__aeabi_memclr@@Base+0xf8>
    458a:	4606      	mov	r6, r0
    458c:	3001      	adds	r0, #1
    458e:	d01c      	beq.n	45ca <get_int_value@@Base+0x92>
    4590:	4630      	mov	r0, r6
    4592:	4621      	mov	r1, r4
    4594:	2220      	movs	r2, #32
    4596:	f002 ed8c 	blx	70b0 <__aeabi_memclr@@Base+0x108>
    459a:	4605      	mov	r5, r0
    459c:	2801      	cmp	r0, #1
    459e:	db0d      	blt.n	45bc <get_int_value@@Base+0x84>
    45a0:	201f      	movs	r0, #31
    45a2:	2d1f      	cmp	r5, #31
    45a4:	bfb8      	it	lt
    45a6:	4628      	movlt	r0, r5
    45a8:	4605      	mov	r5, r0
    45aa:	2801      	cmp	r0, #1
    45ac:	db05      	blt.n	45ba <get_int_value@@Base+0x82>
    45ae:	1960      	adds	r0, r4, r5
    45b0:	f810 1c01 	ldrb.w	r1, [r0, #-1]
    45b4:	1e68      	subs	r0, r5, #1
    45b6:	290a      	cmp	r1, #10
    45b8:	d0f6      	beq.n	45a8 <get_int_value@@Base+0x70>
    45ba:	442c      	add	r4, r5
    45bc:	2000      	movs	r0, #0
    45be:	7020      	strb	r0, [r4, #0]
    45c0:	4630      	mov	r0, r6
    45c2:	f002 ed7e 	blx	70c0 <__aeabi_memclr@@Base+0x118>
    45c6:	e000      	b.n	45ca <get_int_value@@Base+0x92>
    45c8:	2500      	movs	r5, #0
    45ca:	4628      	mov	r0, r5
    45cc:	bd70      	pop	{r4, r5, r6, pc}
    45ce:	d4d4      	bmi.n	457a <get_int_value@@Base+0x42>
    45d0:	b570      	push	{r4, r5, r6, lr}
    45d2:	b08a      	sub	sp, #40	@ 0x28
    45d4:	466d      	mov	r5, sp
    45d6:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    45da:	4629      	mov	r1, r5
    45dc:	f941 0acd 	vst1.64	{d16-d17}, [r1]!
    45e0:	f941 0acf 	vst1.64	{d16-d17}, [r1]
    45e4:	4910      	ldr	r1, [pc, #64]	@ (4628 <get_int_value@@Base+0xf0>)
    45e6:	4479      	add	r1, pc
    45e8:	680e      	ldr	r6, [r1, #0]
    45ea:	6831      	ldr	r1, [r6, #0]
    45ec:	9109      	str	r1, [sp, #36]	@ 0x24
    45ee:	4629      	mov	r1, r5
    45f0:	f7ff ffc4 	bl	457c <get_int_value@@Base+0x44>
    45f4:	490d      	ldr	r1, [pc, #52]	@ (462c <get_int_value@@Base+0xf4>)
    45f6:	4628      	mov	r0, r5
    45f8:	220c      	movs	r2, #12
    45fa:	4479      	add	r1, pc
    45fc:	f002 ed68 	blx	70d0 <__aeabi_memclr@@Base+0x128>
    4600:	490b      	ldr	r1, [pc, #44]	@ (4630 <get_int_value@@Base+0xf8>)
    4602:	4604      	mov	r4, r0
    4604:	2003      	movs	r0, #3
    4606:	462a      	mov	r2, r5
    4608:	2320      	movs	r3, #32
    460a:	4479      	add	r1, pc
    460c:	f002 ed68 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4610:	6830      	ldr	r0, [r6, #0]
    4612:	9909      	ldr	r1, [sp, #36]	@ 0x24
    4614:	1a40      	subs	r0, r0, r1
    4616:	d104      	bne.n	4622 <get_int_value@@Base+0xea>
    4618:	fab4 f084 	clz	r0, r4
    461c:	0940      	lsrs	r0, r0, #5
    461e:	b00a      	add	sp, #40	@ 0x28
    4620:	bd70      	pop	{r4, r5, r6, pc}
    4622:	f002 ed36 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4626:	bf00      	nop
    4628:	458a      	cmp	sl, r1
    462a:	0000      	movs	r0, r0
    462c:	e86f ffff 	strd	pc, pc, [pc], #-1020	@ 4234 <get_int_value@@Base-0x304>	@ 0x3fc
    4630:	e811 ffff 			@ <UNDEFINED> instruction: 0xe811ffff
    4634:	b510      	push	{r4, lr}
    4636:	4806      	ldr	r0, [pc, #24]	@ (4650 <get_int_value@@Base+0x118>)
    4638:	4478      	add	r0, pc
    463a:	f7ff ff7d 	bl	4538 <get_int_value@@Base>
    463e:	4905      	ldr	r1, [pc, #20]	@ (4654 <get_int_value@@Base+0x11c>)
    4640:	4604      	mov	r4, r0
    4642:	2003      	movs	r0, #3
    4644:	4622      	mov	r2, r4
    4646:	4479      	add	r1, pc
    4648:	f002 ed4a 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    464c:	4620      	mov	r0, r4
    464e:	bd10      	pop	{r4, pc}
    4650:	e358      	b.n	4d04 <get_int_value@@Base+0x7cc>
    4652:	ffff eb17 			@ <UNDEFINED> instruction: 0xffffeb17
    4656:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    465a:	41f0      	rors	r0, r6
    465c:	b084      	sub	sp, #16
    465e:	4607      	mov	r7, r0
    4660:	4813      	ldr	r0, [pc, #76]	@ (46b0 <get_int_value@@Base+0x178>)
    4662:	460e      	mov	r6, r1
    4664:	2400      	movs	r4, #0
    4666:	2100      	movs	r1, #0
    4668:	4690      	mov	r8, r2
    466a:	4478      	add	r0, pc
    466c:	6805      	ldr	r5, [r0, #0]
    466e:	6828      	ldr	r0, [r5, #0]
    4670:	9003      	str	r0, [sp, #12]
    4672:	4668      	mov	r0, sp
    4674:	e9cd 4400 	strd	r4, r4, [sp]
    4678:	f002 ed3a 	blx	70f0 <__aeabi_memclr@@Base+0x148>
    467c:	e9dd 0100 	ldrd	r0, r1, [sp]
    4680:	f643 5209 	movw	r2, #15625	@ 0x3d09
    4684:	1bc0      	subs	r0, r0, r7
    4686:	1b89      	subs	r1, r1, r6
    4688:	4350      	muls	r0, r2
    468a:	eb01 1080 	add.w	r0, r1, r0, lsl #6
    468e:	f44f 717a 	mov.w	r1, #1000	@ 0x3e8
    4692:	fb08 f101 	mul.w	r1, r8, r1
    4696:	4288      	cmp	r0, r1
    4698:	bfc8      	it	gt
    469a:	2401      	movgt	r4, #1
    469c:	6828      	ldr	r0, [r5, #0]
    469e:	9903      	ldr	r1, [sp, #12]
    46a0:	1a40      	subs	r0, r0, r1
    46a2:	d103      	bne.n	46ac <get_int_value@@Base+0x174>
    46a4:	4620      	mov	r0, r4
    46a6:	b004      	add	sp, #16
    46a8:	e8bd 81f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, pc}
    46ac:	f002 ecf0 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    46b0:	4506      	cmp	r6, r0
    46b2:	0000      	movs	r0, r0
    46b4:	b510      	push	{r4, lr}
    46b6:	4604      	mov	r4, r0
    46b8:	6800      	ldr	r0, [r0, #0]
    46ba:	b130      	cbz	r0, 46ca <get_int_value@@Base+0x192>
    46bc:	6801      	ldr	r1, [r0, #0]
    46be:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    46c2:	4408      	add	r0, r1
    46c4:	4621      	mov	r1, r4
    46c6:	f002 ed1c 	blx	7100 <__aeabi_memclr@@Base+0x158>
    46ca:	4620      	mov	r0, r4
    46cc:	bd10      	pop	{r4, pc}
    46ce:	f000 bb15 	b.w	4cfc <get_int_value@@Base+0x7c4>
    46d2:	d4d4      	bmi.n	467e <get_int_value@@Base+0x146>
    46d4:	b570      	push	{r4, r5, r6, lr}
    46d6:	b086      	sub	sp, #24
    46d8:	4823      	ldr	r0, [pc, #140]	@ (4768 <get_int_value@@Base+0x230>)
    46da:	4478      	add	r0, pc
    46dc:	6806      	ldr	r6, [r0, #0]
    46de:	6830      	ldr	r0, [r6, #0]
    46e0:	9005      	str	r0, [sp, #20]
    46e2:	ac04      	add	r4, sp, #16
    46e4:	4921      	ldr	r1, [pc, #132]	@ (476c <get_int_value@@Base+0x234>)
    46e6:	4620      	mov	r0, r4
    46e8:	4479      	add	r1, pc
    46ea:	f002 ed12 	blx	7110 <__aeabi_memclr@@Base+0x168>
    46ee:	466d      	mov	r5, sp
    46f0:	4621      	mov	r1, r4
    46f2:	4628      	mov	r0, r5
    46f4:	f000 f844 	bl	4780 <get_int_value@@Base+0x248>
    46f8:	4c1d      	ldr	r4, [pc, #116]	@ (4770 <get_int_value@@Base+0x238>)
    46fa:	4629      	mov	r1, r5
    46fc:	447c      	add	r4, pc
    46fe:	4620      	mov	r0, r4
    4700:	f000 f880 	bl	4804 <get_int_value@@Base+0x2cc>
    4704:	9800      	ldr	r0, [sp, #0]
    4706:	b130      	cbz	r0, 4716 <get_int_value@@Base+0x1de>
    4708:	6801      	ldr	r1, [r0, #0]
    470a:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    470e:	4408      	add	r0, r1
    4710:	4669      	mov	r1, sp
    4712:	f002 ecf6 	blx	7100 <__aeabi_memclr@@Base+0x158>
    4716:	a804      	add	r0, sp, #16
    4718:	f002 ed02 	blx	7120 <__aeabi_memclr@@Base+0x178>
    471c:	6821      	ldr	r1, [r4, #0]
    471e:	b1b1      	cbz	r1, 474e <get_int_value@@Base+0x216>
    4720:	2000      	movs	r0, #0
    4722:	466c      	mov	r4, sp
    4724:	e9cd 0000 	strd	r0, r0, [sp]
    4728:	9002      	str	r0, [sp, #8]
    472a:	6808      	ldr	r0, [r1, #0]
    472c:	6943      	ldr	r3, [r0, #20]
    472e:	4a12      	ldr	r2, [pc, #72]	@ (4778 <get_int_value@@Base+0x240>)
    4730:	4620      	mov	r0, r4
    4732:	447a      	add	r2, pc
    4734:	4798      	blx	r3
    4736:	9a00      	ldr	r2, [sp, #0]
    4738:	b122      	cbz	r2, 4744 <get_int_value@@Base+0x20c>
    473a:	4910      	ldr	r1, [pc, #64]	@ (477c <get_int_value@@Base+0x244>)
    473c:	2003      	movs	r0, #3
    473e:	4479      	add	r1, pc
    4740:	f002 ecce 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4744:	f104 0008 	add.w	r0, r4, #8
    4748:	f002 ecf2 	blx	7130 <__aeabi_memclr@@Base+0x188>
    474c:	e004      	b.n	4758 <get_int_value@@Base+0x220>
    474e:	4909      	ldr	r1, [pc, #36]	@ (4774 <get_int_value@@Base+0x23c>)
    4750:	2003      	movs	r0, #3
    4752:	4479      	add	r1, pc
    4754:	f002 ecc4 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4758:	6830      	ldr	r0, [r6, #0]
    475a:	9905      	ldr	r1, [sp, #20]
    475c:	1a40      	subs	r0, r0, r1
    475e:	d101      	bne.n	4764 <get_int_value@@Base+0x22c>
    4760:	b006      	add	sp, #24
    4762:	bd70      	pop	{r4, r5, r6, pc}
    4764:	f002 ec94 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4768:	4496      	add	lr, r2
    476a:	0000      	movs	r0, r0
    476c:	e9ac ffff 			@ <UNDEFINED> instruction: 0xe9acffff
    4770:	56e8      	ldrsb	r0, [r5, r3]
    4772:	0000      	movs	r0, r0
    4774:	ea57 ffff 			@ <UNDEFINED> instruction: 0xea57ffff
    4778:	56b6      	ldrsb	r6, [r6, r2]
    477a:	0000      	movs	r0, r0
    477c:	e5d1      	b.n	4322 <get_int_value@@Base-0x216>
    477e:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    4782:	43f0      	mvns	r0, r6
    4784:	b085      	sub	sp, #20
    4786:	4681      	mov	r9, r0
    4788:	481b      	ldr	r0, [pc, #108]	@ (47f8 <get_int_value@@Base+0x2c0>)
    478a:	460e      	mov	r6, r1
    478c:	f10d 0804 	add.w	r8, sp, #4
    4790:	4478      	add	r0, pc
    4792:	6805      	ldr	r5, [r0, #0]
    4794:	6828      	ldr	r0, [r5, #0]
    4796:	9004      	str	r0, [sp, #16]
    4798:	4640      	mov	r0, r8
    479a:	4918      	ldr	r1, [pc, #96]	@ (47fc <get_int_value@@Base+0x2c4>)
    479c:	4479      	add	r1, pc
    479e:	f002 ecb8 	blx	7110 <__aeabi_memclr@@Base+0x168>
    47a2:	2400      	movs	r4, #0
    47a4:	9402      	str	r4, [sp, #8]
    47a6:	4816      	ldr	r0, [pc, #88]	@ (4800 <get_int_value@@Base+0x2c8>)
    47a8:	af02      	add	r7, sp, #8
    47aa:	4478      	add	r0, pc
    47ac:	6801      	ldr	r1, [r0, #0]
    47ae:	4638      	mov	r0, r7
    47b0:	f002 ecc6 	blx	7140 <__aeabi_memclr@@Base+0x198>
    47b4:	4641      	mov	r1, r8
    47b6:	f002 eccc 	blx	7150 <__aeabi_memclr@@Base+0x1a8>
    47ba:	9403      	str	r4, [sp, #12]
    47bc:	ac03      	add	r4, sp, #12
    47be:	4639      	mov	r1, r7
    47c0:	4620      	mov	r0, r4
    47c2:	f002 ecbe 	blx	7140 <__aeabi_memclr@@Base+0x198>
    47c6:	4631      	mov	r1, r6
    47c8:	f002 ecc2 	blx	7150 <__aeabi_memclr@@Base+0x1a8>
    47cc:	4648      	mov	r0, r9
    47ce:	4621      	mov	r1, r4
    47d0:	f000 faaa 	bl	4d28 <get_int_value@@Base+0x7f0>
    47d4:	4620      	mov	r0, r4
    47d6:	f002 eca4 	blx	7120 <__aeabi_memclr@@Base+0x178>
    47da:	4638      	mov	r0, r7
    47dc:	f002 eca0 	blx	7120 <__aeabi_memclr@@Base+0x178>
    47e0:	4640      	mov	r0, r8
    47e2:	f002 ec9e 	blx	7120 <__aeabi_memclr@@Base+0x178>
    47e6:	6828      	ldr	r0, [r5, #0]
    47e8:	9904      	ldr	r1, [sp, #16]
    47ea:	1a40      	subs	r0, r0, r1
    47ec:	d102      	bne.n	47f4 <get_int_value@@Base+0x2bc>
    47ee:	b005      	add	sp, #20
    47f0:	e8bd 83f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, pc}
    47f4:	f002 ec4c 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    47f8:	43e0      	mvns	r0, r4
    47fa:	0000      	movs	r0, r0
    47fc:	e06e      	b.n	48dc <get_int_value@@Base+0x3a4>
    47fe:	ffff 43ca 			@ <UNDEFINED> instruction: 0xffff43ca
    4802:	0000      	movs	r0, r0
    4804:	b570      	push	{r4, r5, r6, lr}
    4806:	6806      	ldr	r6, [r0, #0]
    4808:	460d      	mov	r5, r1
    480a:	4604      	mov	r4, r0
    480c:	b136      	cbz	r6, 481c <get_int_value@@Base+0x2e4>
    480e:	6830      	ldr	r0, [r6, #0]
    4810:	4621      	mov	r1, r4
    4812:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    4816:	4430      	add	r0, r6
    4818:	f002 ec72 	blx	7100 <__aeabi_memclr@@Base+0x158>
    481c:	6820      	ldr	r0, [r4, #0]
    481e:	4286      	cmp	r6, r0
    4820:	d001      	beq.n	4826 <get_int_value@@Base+0x2ee>
    4822:	f002 ec9e 	blx	7160 <__aeabi_memclr@@Base+0x1b8>
    4826:	6828      	ldr	r0, [r5, #0]
    4828:	6020      	str	r0, [r4, #0]
    482a:	2000      	movs	r0, #0
    482c:	6028      	str	r0, [r5, #0]
    482e:	4620      	mov	r0, r4
    4830:	bd70      	pop	{r4, r5, r6, pc}
    4832:	d4d4      	bmi.n	47de <get_int_value@@Base+0x2a6>
    4834:	e92d 41f0 	stmdb	sp!, {r4, r5, r6, r7, r8, lr}
    4838:	b086      	sub	sp, #24
    483a:	460d      	mov	r5, r1
    483c:	4925      	ldr	r1, [pc, #148]	@ (48d4 <get_int_value@@Base+0x39c>)
    483e:	4479      	add	r1, pc
    4840:	680f      	ldr	r7, [r1, #0]
    4842:	6839      	ldr	r1, [r7, #0]
    4844:	9105      	str	r1, [sp, #20]
    4846:	4924      	ldr	r1, [pc, #144]	@ (48d8 <get_int_value@@Base+0x3a0>)
    4848:	4479      	add	r1, pc
    484a:	6809      	ldr	r1, [r1, #0]
    484c:	b311      	cbz	r1, 4894 <get_int_value@@Base+0x35c>
    484e:	4b24      	ldr	r3, [pc, #144]	@ (48e0 <get_int_value@@Base+0x3a8>)
    4850:	f04f 34ff 	mov.w	r4, #4294967295	@ 0xffffffff
    4854:	447b      	add	r3, pc
    4856:	e9d3 2300 	ldrd	r2, r3, [r3]
    485a:	429a      	cmp	r2, r3
    485c:	d007      	beq.n	486e <get_int_value@@Base+0x336>
    485e:	b2c0      	uxtb	r0, r0
    4860:	7b16      	ldrb	r6, [r2, #12]
    4862:	4286      	cmp	r6, r0
    4864:	bf08      	it	eq
    4866:	6854      	ldreq	r4, [r2, #4]
    4868:	3210      	adds	r2, #16
    486a:	4293      	cmp	r3, r2
    486c:	d1f8      	bne.n	4860 <get_int_value@@Base+0x328>
    486e:	2000      	movs	r0, #0
    4870:	f10d 0808 	add.w	r8, sp, #8
    4874:	4622      	mov	r2, r4
    4876:	462b      	mov	r3, r5
    4878:	e9cd 0002 	strd	r0, r0, [sp, #8]
    487c:	9004      	str	r0, [sp, #16]
    487e:	6808      	ldr	r0, [r1, #0]
    4880:	6906      	ldr	r6, [r0, #16]
    4882:	4640      	mov	r0, r8
    4884:	47b0      	blx	r6
    4886:	9802      	ldr	r0, [sp, #8]
    4888:	686a      	ldr	r2, [r5, #4]
    488a:	b178      	cbz	r0, 48ac <get_int_value@@Base+0x374>
    488c:	9000      	str	r0, [sp, #0]
    488e:	4916      	ldr	r1, [pc, #88]	@ (48e8 <get_int_value@@Base+0x3b0>)
    4890:	4479      	add	r1, pc
    4892:	e00d      	b.n	48b0 <get_int_value@@Base+0x378>
    4894:	6838      	ldr	r0, [r7, #0]
    4896:	9905      	ldr	r1, [sp, #20]
    4898:	1a40      	subs	r0, r0, r1
    489a:	d118      	bne.n	48ce <get_int_value@@Base+0x396>
    489c:	490f      	ldr	r1, [pc, #60]	@ (48dc <get_int_value@@Base+0x3a4>)
    489e:	2003      	movs	r0, #3
    48a0:	4479      	add	r1, pc
    48a2:	b006      	add	sp, #24
    48a4:	e8bd 41f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, lr}
    48a8:	f002 bb84 	b.w	6fb4 <__aeabi_memclr@@Base+0xc>
    48ac:	490d      	ldr	r1, [pc, #52]	@ (48e4 <get_int_value@@Base+0x3ac>)
    48ae:	4479      	add	r1, pc
    48b0:	2003      	movs	r0, #3
    48b2:	4623      	mov	r3, r4
    48b4:	f002 ec14 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    48b8:	f108 0008 	add.w	r0, r8, #8
    48bc:	f002 ec38 	blx	7130 <__aeabi_memclr@@Base+0x188>
    48c0:	6838      	ldr	r0, [r7, #0]
    48c2:	9905      	ldr	r1, [sp, #20]
    48c4:	1a40      	subs	r0, r0, r1
    48c6:	d102      	bne.n	48ce <get_int_value@@Base+0x396>
    48c8:	b006      	add	sp, #24
    48ca:	e8bd 81f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, pc}
    48ce:	f002 ebe0 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    48d2:	bf00      	nop
    48d4:	4332      	orrs	r2, r6
    48d6:	0000      	movs	r0, r0
    48d8:	559c      	strb	r4, [r3, r6]
    48da:	0000      	movs	r0, r0
    48dc:	eb1d ffff 			@ <UNDEFINED> instruction: 0xeb1dffff
    48e0:	5594      	strb	r4, [r2, r6]
    48e2:	0000      	movs	r0, r0
    48e4:	e5c8      	b.n	4478 <get_int_value@@Base-0xc0>
    48e6:	ffff df3d 	vcvt.u32.f32	d29, d29, #1
    48ea:	ffff b510 	vsli.32	d27, d0, #31
    48ee:	b088      	sub	sp, #32
    48f0:	4917      	ldr	r1, [pc, #92]	@ (4950 <get_int_value@@Base+0x418>)
    48f2:	4479      	add	r1, pc
    48f4:	680c      	ldr	r4, [r1, #0]
    48f6:	6821      	ldr	r1, [r4, #0]
    48f8:	9107      	str	r1, [sp, #28]
    48fa:	4916      	ldr	r1, [pc, #88]	@ (4954 <get_int_value@@Base+0x41c>)
    48fc:	4479      	add	r1, pc
    48fe:	680a      	ldr	r2, [r1, #0]
    4900:	2a01      	cmp	r2, #1
    4902:	d01c      	beq.n	493e <get_int_value@@Base+0x406>
    4904:	2201      	movs	r2, #1
    4906:	ea20 70e0 	bic.w	r0, r0, r0, asr #31
    490a:	600a      	str	r2, [r1, #0]
    490c:	2100      	movs	r1, #0
    490e:	e9cd 1102 	strd	r1, r1, [sp, #8]
    4912:	f8cd 1011 	str.w	r1, [sp, #17]
    4916:	f8cd 100d 	str.w	r1, [sp, #13]
    491a:	21ff      	movs	r1, #255	@ 0xff
    491c:	28ff      	cmp	r0, #255	@ 0xff
    491e:	bfb8      	it	lt
    4920:	4601      	movlt	r1, r0
    4922:	f04f 407f 	mov.w	r0, #4278190080	@ 0xff000000
    4926:	ea40 2001 	orr.w	r0, r0, r1, lsl #8
    492a:	4669      	mov	r1, sp
    492c:	9001      	str	r0, [sp, #4]
    492e:	480a      	ldr	r0, [pc, #40]	@ (4958 <get_int_value@@Base+0x420>)
    4930:	4478      	add	r0, pc
    4932:	6800      	ldr	r0, [r0, #0]
    4934:	3008      	adds	r0, #8
    4936:	9000      	str	r0, [sp, #0]
    4938:	2003      	movs	r0, #3
    493a:	f7ff ff7b 	bl	4834 <get_int_value@@Base+0x2fc>
    493e:	6820      	ldr	r0, [r4, #0]
    4940:	9907      	ldr	r1, [sp, #28]
    4942:	1a40      	subs	r0, r0, r1
    4944:	d101      	bne.n	494a <get_int_value@@Base+0x412>
    4946:	b008      	add	sp, #32
    4948:	bd10      	pop	{r4, pc}
    494a:	f002 eba2 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    494e:	bf00      	nop
    4950:	427e      	negs	r6, r7
    4952:	0000      	movs	r0, r0
    4954:	54fc      	strb	r4, [r7, r3]
    4956:	0000      	movs	r0, r0
    4958:	4248      	negs	r0, r1
    495a:	0000      	movs	r0, r0
    495c:	b570      	push	{r4, r5, r6, lr}
    495e:	b088      	sub	sp, #32
    4960:	485b      	ldr	r0, [pc, #364]	@ (4ad0 <get_int_value@@Base+0x598>)
    4962:	4478      	add	r0, pc
    4964:	6806      	ldr	r6, [r0, #0]
    4966:	6830      	ldr	r0, [r6, #0]
    4968:	9007      	str	r0, [sp, #28]
    496a:	485a      	ldr	r0, [pc, #360]	@ (4ad4 <get_int_value@@Base+0x59c>)
    496c:	4478      	add	r0, pc
    496e:	f7ff fde3 	bl	4538 <get_int_value@@Base>
    4972:	4959      	ldr	r1, [pc, #356]	@ (4ad8 <get_int_value@@Base+0x5a0>)
    4974:	4604      	mov	r4, r0
    4976:	2003      	movs	r0, #3
    4978:	4622      	mov	r2, r4
    497a:	4479      	add	r1, pc
    497c:	f002 ebb0 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4980:	4956      	ldr	r1, [pc, #344]	@ (4adc <get_int_value@@Base+0x5a4>)
    4982:	2003      	movs	r0, #3
    4984:	4479      	add	r1, pc
    4986:	f002 ebac 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    498a:	4855      	ldr	r0, [pc, #340]	@ (4ae0 <get_int_value@@Base+0x5a8>)
    498c:	4478      	add	r0, pc
    498e:	f002 ebf0 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    4992:	4854      	ldr	r0, [pc, #336]	@ (4ae4 <get_int_value@@Base+0x5ac>)
    4994:	4478      	add	r0, pc
    4996:	f7ff fe1b 	bl	45d0 <get_int_value@@Base+0x98>
    499a:	4953      	ldr	r1, [pc, #332]	@ (4ae8 <get_int_value@@Base+0x5b0>)
    499c:	4605      	mov	r5, r0
    499e:	2003      	movs	r0, #3
    49a0:	462a      	mov	r2, r5
    49a2:	4479      	add	r1, pc
    49a4:	f002 eb9c 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    49a8:	2d01      	cmp	r5, #1
    49aa:	d135      	bne.n	4a18 <get_int_value@@Base+0x4e0>
    49ac:	484f      	ldr	r0, [pc, #316]	@ (4aec <get_int_value@@Base+0x5b4>)
    49ae:	4478      	add	r0, pc
    49b0:	6801      	ldr	r1, [r0, #0]
    49b2:	2902      	cmp	r1, #2
    49b4:	d012      	beq.n	49dc <get_int_value@@Base+0x4a4>
    49b6:	2102      	movs	r1, #2
    49b8:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    49bc:	6001      	str	r1, [r0, #0]
    49be:	a901      	add	r1, sp, #4
    49c0:	1d08      	adds	r0, r1, #4
    49c2:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    49c6:	2000      	movs	r0, #0
    49c8:	f88d 0018 	strb.w	r0, [sp, #24]
    49cc:	4848      	ldr	r0, [pc, #288]	@ (4af0 <get_int_value@@Base+0x5b8>)
    49ce:	4478      	add	r0, pc
    49d0:	6800      	ldr	r0, [r0, #0]
    49d2:	3008      	adds	r0, #8
    49d4:	9001      	str	r0, [sp, #4]
    49d6:	2003      	movs	r0, #3
    49d8:	f7ff ff2c 	bl	4834 <get_int_value@@Base+0x2fc>
    49dc:	4845      	ldr	r0, [pc, #276]	@ (4af4 <get_int_value@@Base+0x5bc>)
    49de:	4478      	add	r0, pc
    49e0:	6801      	ldr	r1, [r0, #0]
    49e2:	2902      	cmp	r1, #2
    49e4:	d012      	beq.n	4a0c <get_int_value@@Base+0x4d4>
    49e6:	2102      	movs	r1, #2
    49e8:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    49ec:	6001      	str	r1, [r0, #0]
    49ee:	a901      	add	r1, sp, #4
    49f0:	1d08      	adds	r0, r1, #4
    49f2:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    49f6:	2000      	movs	r0, #0
    49f8:	f88d 0018 	strb.w	r0, [sp, #24]
    49fc:	483e      	ldr	r0, [pc, #248]	@ (4af8 <get_int_value@@Base+0x5c0>)
    49fe:	4478      	add	r0, pc
    4a00:	6800      	ldr	r0, [r0, #0]
    4a02:	3008      	adds	r0, #8
    4a04:	9001      	str	r0, [sp, #4]
    4a06:	2003      	movs	r0, #3
    4a08:	f7ff ff14 	bl	4834 <get_int_value@@Base+0x2fc>
    4a0c:	493b      	ldr	r1, [pc, #236]	@ (4afc <get_int_value@@Base+0x5c4>)
    4a0e:	2003      	movs	r0, #3
    4a10:	4479      	add	r1, pc
    4a12:	f002 eb66 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4a16:	e04d      	b.n	4ab4 <get_int_value@@Base+0x57c>
    4a18:	2c64      	cmp	r4, #100	@ 0x64
    4a1a:	d130      	bne.n	4a7e <get_int_value@@Base+0x546>
    4a1c:	483a      	ldr	r0, [pc, #232]	@ (4b08 <get_int_value@@Base+0x5d0>)
    4a1e:	4478      	add	r0, pc
    4a20:	6801      	ldr	r1, [r0, #0]
    4a22:	2902      	cmp	r1, #2
    4a24:	d012      	beq.n	4a4c <get_int_value@@Base+0x514>
    4a26:	2102      	movs	r1, #2
    4a28:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4a2c:	6001      	str	r1, [r0, #0]
    4a2e:	a901      	add	r1, sp, #4
    4a30:	1d08      	adds	r0, r1, #4
    4a32:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4a36:	2000      	movs	r0, #0
    4a38:	f88d 0018 	strb.w	r0, [sp, #24]
    4a3c:	4833      	ldr	r0, [pc, #204]	@ (4b0c <get_int_value@@Base+0x5d4>)
    4a3e:	4478      	add	r0, pc
    4a40:	6800      	ldr	r0, [r0, #0]
    4a42:	3008      	adds	r0, #8
    4a44:	9001      	str	r0, [sp, #4]
    4a46:	2003      	movs	r0, #3
    4a48:	f7ff fef4 	bl	4834 <get_int_value@@Base+0x2fc>
    4a4c:	4830      	ldr	r0, [pc, #192]	@ (4b10 <get_int_value@@Base+0x5d8>)
    4a4e:	4478      	add	r0, pc
    4a50:	6801      	ldr	r1, [r0, #0]
    4a52:	2902      	cmp	r1, #2
    4a54:	d02e      	beq.n	4ab4 <get_int_value@@Base+0x57c>
    4a56:	2102      	movs	r1, #2
    4a58:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4a5c:	6001      	str	r1, [r0, #0]
    4a5e:	a901      	add	r1, sp, #4
    4a60:	1d08      	adds	r0, r1, #4
    4a62:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4a66:	2000      	movs	r0, #0
    4a68:	f88d 0018 	strb.w	r0, [sp, #24]
    4a6c:	4829      	ldr	r0, [pc, #164]	@ (4b14 <get_int_value@@Base+0x5dc>)
    4a6e:	4478      	add	r0, pc
    4a70:	6800      	ldr	r0, [r0, #0]
    4a72:	3008      	adds	r0, #8
    4a74:	9001      	str	r0, [sp, #4]
    4a76:	2003      	movs	r0, #3
    4a78:	f7ff fedc 	bl	4834 <get_int_value@@Base+0x2fc>
    4a7c:	e01a      	b.n	4ab4 <get_int_value@@Base+0x57c>
    4a7e:	4820      	ldr	r0, [pc, #128]	@ (4b00 <get_int_value@@Base+0x5c8>)
    4a80:	4478      	add	r0, pc
    4a82:	6801      	ldr	r1, [r0, #0]
    4a84:	2902      	cmp	r1, #2
    4a86:	d012      	beq.n	4aae <get_int_value@@Base+0x576>
    4a88:	2102      	movs	r1, #2
    4a8a:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4a8e:	6001      	str	r1, [r0, #0]
    4a90:	a901      	add	r1, sp, #4
    4a92:	1d08      	adds	r0, r1, #4
    4a94:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4a98:	2000      	movs	r0, #0
    4a9a:	f88d 0018 	strb.w	r0, [sp, #24]
    4a9e:	4819      	ldr	r0, [pc, #100]	@ (4b04 <get_int_value@@Base+0x5cc>)
    4aa0:	4478      	add	r0, pc
    4aa2:	6800      	ldr	r0, [r0, #0]
    4aa4:	3008      	adds	r0, #8
    4aa6:	9001      	str	r0, [sp, #4]
    4aa8:	2003      	movs	r0, #3
    4aaa:	f7ff fec3 	bl	4834 <get_int_value@@Base+0x2fc>
    4aae:	20ff      	movs	r0, #255	@ 0xff
    4ab0:	f7ff ff1c 	bl	48ec <get_int_value@@Base+0x3b4>
    4ab4:	4818      	ldr	r0, [pc, #96]	@ (4b18 <get_int_value@@Base+0x5e0>)
    4ab6:	4478      	add	r0, pc
    4ab8:	f002 eb62 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    4abc:	6830      	ldr	r0, [r6, #0]
    4abe:	9907      	ldr	r1, [sp, #28]
    4ac0:	1a40      	subs	r0, r0, r1
    4ac2:	d102      	bne.n	4aca <get_int_value@@Base+0x592>
    4ac4:	2000      	movs	r0, #0
    4ac6:	b008      	add	sp, #32
    4ac8:	bd70      	pop	{r4, r5, r6, pc}
    4aca:	f002 eae2 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4ace:	bf00      	nop
    4ad0:	420e      	tst	r6, r1
    4ad2:	0000      	movs	r0, r0
    4ad4:	e814 ffff 			@ <UNDEFINED> instruction: 0xe814ffff
    4ad8:	dedd      	udf	#221	@ 0xdd
    4ada:	ffff df9e 			@ <UNDEFINED> instruction: 0xffffdf9e
    4ade:	ffff 5454 	vsri.32	<illegal reg q10.5>, q2, #1
    4ae2:	0000      	movs	r0, r0
    4ae4:	e6d9      	b.n	489a <get_int_value@@Base+0x362>
    4ae6:	ffff ded7 			@ <UNDEFINED> instruction: 0xffffded7
    4aea:	ffff 544a 	vmls.i<illegal width 64>	<illegal reg q10.5>, <illegal reg q7.5>, d10[0]
    4aee:	0000      	movs	r0, r0
    4af0:	41aa      	sbcs	r2, r5
    4af2:	0000      	movs	r0, r0
    4af4:	5416      	strb	r6, [r2, r0]
    4af6:	0000      	movs	r0, r0
    4af8:	417a      	adcs	r2, r7
    4afa:	0000      	movs	r0, r0
    4afc:	e2be      	b.n	507c <get_int_value@@Base+0xb44>
    4afe:	ffff 5374 	vrsra.u32	<illegal reg q10.5>, q10, #1
    4b02:	0000      	movs	r0, r0
    4b04:	40d8      	lsrs	r0, r3
    4b06:	0000      	movs	r0, r0
    4b08:	53da      	strh	r2, [r3, r7]
    4b0a:	0000      	movs	r0, r0
    4b0c:	413a      	asrs	r2, r7
    4b0e:	0000      	movs	r0, r0
    4b10:	53a6      	strh	r6, [r4, r6]
    4b12:	0000      	movs	r0, r0
    4b14:	410a      	asrs	r2, r1
    4b16:	0000      	movs	r0, r0
    4b18:	532a      	strh	r2, [r5, r4]
    4b1a:	0000      	movs	r0, r0
    4b1c:	b5b0      	push	{r4, r5, r7, lr}
    4b1e:	b088      	sub	sp, #32
    4b20:	483c      	ldr	r0, [pc, #240]	@ (4c14 <get_int_value@@Base+0x6dc>)
    4b22:	4478      	add	r0, pc
    4b24:	6805      	ldr	r5, [r0, #0]
    4b26:	6828      	ldr	r0, [r5, #0]
    4b28:	9007      	str	r0, [sp, #28]
    4b2a:	2003      	movs	r0, #3
    4b2c:	493a      	ldr	r1, [pc, #232]	@ (4c18 <get_int_value@@Base+0x6e0>)
    4b2e:	4479      	add	r1, pc
    4b30:	f002 ead6 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4b34:	4839      	ldr	r0, [pc, #228]	@ (4c1c <get_int_value@@Base+0x6e4>)
    4b36:	4478      	add	r0, pc
    4b38:	f002 eb1a 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    4b3c:	4838      	ldr	r0, [pc, #224]	@ (4c20 <get_int_value@@Base+0x6e8>)
    4b3e:	4478      	add	r0, pc
    4b40:	f7ff fd46 	bl	45d0 <get_int_value@@Base+0x98>
    4b44:	4937      	ldr	r1, [pc, #220]	@ (4c24 <get_int_value@@Base+0x6ec>)
    4b46:	4604      	mov	r4, r0
    4b48:	2003      	movs	r0, #3
    4b4a:	4622      	mov	r2, r4
    4b4c:	4479      	add	r1, pc
    4b4e:	f002 eac8 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4b52:	2c01      	cmp	r4, #1
    4b54:	d135      	bne.n	4bc2 <get_int_value@@Base+0x68a>
    4b56:	4834      	ldr	r0, [pc, #208]	@ (4c28 <get_int_value@@Base+0x6f0>)
    4b58:	4478      	add	r0, pc
    4b5a:	6801      	ldr	r1, [r0, #0]
    4b5c:	2902      	cmp	r1, #2
    4b5e:	d012      	beq.n	4b86 <get_int_value@@Base+0x64e>
    4b60:	2102      	movs	r1, #2
    4b62:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4b66:	6001      	str	r1, [r0, #0]
    4b68:	a901      	add	r1, sp, #4
    4b6a:	1d08      	adds	r0, r1, #4
    4b6c:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4b70:	2000      	movs	r0, #0
    4b72:	f88d 0018 	strb.w	r0, [sp, #24]
    4b76:	482d      	ldr	r0, [pc, #180]	@ (4c2c <get_int_value@@Base+0x6f4>)
    4b78:	4478      	add	r0, pc
    4b7a:	6800      	ldr	r0, [r0, #0]
    4b7c:	3008      	adds	r0, #8
    4b7e:	9001      	str	r0, [sp, #4]
    4b80:	2003      	movs	r0, #3
    4b82:	f7ff fe57 	bl	4834 <get_int_value@@Base+0x2fc>
    4b86:	482a      	ldr	r0, [pc, #168]	@ (4c30 <get_int_value@@Base+0x6f8>)
    4b88:	4478      	add	r0, pc
    4b8a:	6801      	ldr	r1, [r0, #0]
    4b8c:	2902      	cmp	r1, #2
    4b8e:	d012      	beq.n	4bb6 <get_int_value@@Base+0x67e>
    4b90:	2102      	movs	r1, #2
    4b92:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4b96:	6001      	str	r1, [r0, #0]
    4b98:	a901      	add	r1, sp, #4
    4b9a:	1d08      	adds	r0, r1, #4
    4b9c:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4ba0:	2000      	movs	r0, #0
    4ba2:	f88d 0018 	strb.w	r0, [sp, #24]
    4ba6:	4823      	ldr	r0, [pc, #140]	@ (4c34 <get_int_value@@Base+0x6fc>)
    4ba8:	4478      	add	r0, pc
    4baa:	6800      	ldr	r0, [r0, #0]
    4bac:	3008      	adds	r0, #8
    4bae:	9001      	str	r0, [sp, #4]
    4bb0:	2003      	movs	r0, #3
    4bb2:	f7ff fe3f 	bl	4834 <get_int_value@@Base+0x2fc>
    4bb6:	4920      	ldr	r1, [pc, #128]	@ (4c38 <get_int_value@@Base+0x700>)
    4bb8:	2003      	movs	r0, #3
    4bba:	4479      	add	r1, pc
    4bbc:	f002 ea90 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4bc0:	e01a      	b.n	4bf8 <get_int_value@@Base+0x6c0>
    4bc2:	481e      	ldr	r0, [pc, #120]	@ (4c3c <get_int_value@@Base+0x704>)
    4bc4:	4478      	add	r0, pc
    4bc6:	6801      	ldr	r1, [r0, #0]
    4bc8:	2902      	cmp	r1, #2
    4bca:	d012      	beq.n	4bf2 <get_int_value@@Base+0x6ba>
    4bcc:	2102      	movs	r1, #2
    4bce:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4bd2:	6001      	str	r1, [r0, #0]
    4bd4:	a901      	add	r1, sp, #4
    4bd6:	1d08      	adds	r0, r1, #4
    4bd8:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4bdc:	2000      	movs	r0, #0
    4bde:	f88d 0018 	strb.w	r0, [sp, #24]
    4be2:	4817      	ldr	r0, [pc, #92]	@ (4c40 <get_int_value@@Base+0x708>)
    4be4:	4478      	add	r0, pc
    4be6:	6800      	ldr	r0, [r0, #0]
    4be8:	3008      	adds	r0, #8
    4bea:	9001      	str	r0, [sp, #4]
    4bec:	2003      	movs	r0, #3
    4bee:	f7ff fe21 	bl	4834 <get_int_value@@Base+0x2fc>
    4bf2:	20ff      	movs	r0, #255	@ 0xff
    4bf4:	f7ff fe7a 	bl	48ec <get_int_value@@Base+0x3b4>
    4bf8:	4812      	ldr	r0, [pc, #72]	@ (4c44 <get_int_value@@Base+0x70c>)
    4bfa:	4478      	add	r0, pc
    4bfc:	f002 eac0 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    4c00:	6828      	ldr	r0, [r5, #0]
    4c02:	9907      	ldr	r1, [sp, #28]
    4c04:	1a40      	subs	r0, r0, r1
    4c06:	d102      	bne.n	4c0e <get_int_value@@Base+0x6d6>
    4c08:	2000      	movs	r0, #0
    4c0a:	b008      	add	sp, #32
    4c0c:	bdb0      	pop	{r4, r5, r7, pc}
    4c0e:	f002 ea40 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4c12:	bf00      	nop
    4c14:	404e      	eors	r6, r1
    4c16:	0000      	movs	r0, r0
    4c18:	e319      	b.n	524e <get_int_value@@Base+0xd16>
    4c1a:	ffff 52aa 	vsubl.u<illegal width 64>	<illegal reg q10.5>, d31, d26
    4c1e:	0000      	movs	r0, r0
    4c20:	e52f      	b.n	4682 <get_int_value@@Base+0x14a>
    4c22:	ffff dd2d 			@ <UNDEFINED> instruction: 0xffffdd2d
    4c26:	ffff 52a0 	vsubl.u<illegal width 64>	<illegal reg q10.5>, d31, d16
    4c2a:	0000      	movs	r0, r0
    4c2c:	4000      	ands	r0, r0
    4c2e:	0000      	movs	r0, r0
    4c30:	526c      	strh	r4, [r5, r1]
    4c32:	0000      	movs	r0, r0
    4c34:	3fd0      	subs	r7, #208	@ 0xd0
    4c36:	0000      	movs	r0, r0
    4c38:	e776      	b.n	4b28 <get_int_value@@Base+0x5f0>
    4c3a:	ffff 5230 	vrshr.u32	d21, d16, #1
    4c3e:	0000      	movs	r0, r0
    4c40:	3f94      	subs	r7, #148	@ 0x94
    4c42:	0000      	movs	r0, r0
    4c44:	51e6      	str	r6, [r4, r7]
    4c46:	0000      	movs	r0, r0
    4c48:	b5b0      	push	{r4, r5, r7, lr}
    4c4a:	b088      	sub	sp, #32
    4c4c:	4824      	ldr	r0, [pc, #144]	@ (4ce0 <get_int_value@@Base+0x7a8>)
    4c4e:	4478      	add	r0, pc
    4c50:	6804      	ldr	r4, [r0, #0]
    4c52:	6820      	ldr	r0, [r4, #0]
    4c54:	9007      	str	r0, [sp, #28]
    4c56:	2003      	movs	r0, #3
    4c58:	4922      	ldr	r1, [pc, #136]	@ (4ce4 <get_int_value@@Base+0x7ac>)
    4c5a:	4479      	add	r1, pc
    4c5c:	f002 ea40 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4c60:	4821      	ldr	r0, [pc, #132]	@ (4ce8 <get_int_value@@Base+0x7b0>)
    4c62:	4478      	add	r0, pc
    4c64:	f002 ea84 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    4c68:	4820      	ldr	r0, [pc, #128]	@ (4cec <get_int_value@@Base+0x7b4>)
    4c6a:	4478      	add	r0, pc
    4c6c:	6801      	ldr	r1, [r0, #0]
    4c6e:	4d20      	ldr	r5, [pc, #128]	@ (4cf0 <get_int_value@@Base+0x7b8>)
    4c70:	2902      	cmp	r1, #2
    4c72:	447d      	add	r5, pc
    4c74:	d010      	beq.n	4c98 <get_int_value@@Base+0x760>
    4c76:	2102      	movs	r1, #2
    4c78:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4c7c:	6001      	str	r1, [r0, #0]
    4c7e:	a901      	add	r1, sp, #4
    4c80:	1d08      	adds	r0, r1, #4
    4c82:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4c86:	2000      	movs	r0, #0
    4c88:	f88d 0018 	strb.w	r0, [sp, #24]
    4c8c:	6828      	ldr	r0, [r5, #0]
    4c8e:	3008      	adds	r0, #8
    4c90:	9001      	str	r0, [sp, #4]
    4c92:	2003      	movs	r0, #3
    4c94:	f7ff fdce 	bl	4834 <get_int_value@@Base+0x2fc>
    4c98:	4816      	ldr	r0, [pc, #88]	@ (4cf4 <get_int_value@@Base+0x7bc>)
    4c9a:	4478      	add	r0, pc
    4c9c:	6801      	ldr	r1, [r0, #0]
    4c9e:	2902      	cmp	r1, #2
    4ca0:	d010      	beq.n	4cc4 <get_int_value@@Base+0x78c>
    4ca2:	2102      	movs	r1, #2
    4ca4:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4ca8:	6001      	str	r1, [r0, #0]
    4caa:	a901      	add	r1, sp, #4
    4cac:	1d08      	adds	r0, r1, #4
    4cae:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    4cb2:	2000      	movs	r0, #0
    4cb4:	f88d 0018 	strb.w	r0, [sp, #24]
    4cb8:	6828      	ldr	r0, [r5, #0]
    4cba:	3008      	adds	r0, #8
    4cbc:	9001      	str	r0, [sp, #4]
    4cbe:	2003      	movs	r0, #3
    4cc0:	f7ff fdb8 	bl	4834 <get_int_value@@Base+0x2fc>
    4cc4:	480c      	ldr	r0, [pc, #48]	@ (4cf8 <get_int_value@@Base+0x7c0>)
    4cc6:	4478      	add	r0, pc
    4cc8:	f002 ea5a 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    4ccc:	6820      	ldr	r0, [r4, #0]
    4cce:	9907      	ldr	r1, [sp, #28]
    4cd0:	1a40      	subs	r0, r0, r1
    4cd2:	d102      	bne.n	4cda <get_int_value@@Base+0x7a2>
    4cd4:	2000      	movs	r0, #0
    4cd6:	b008      	add	sp, #32
    4cd8:	bdb0      	pop	{r4, r5, r7, pc}
    4cda:	f002 e9da 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4cde:	bf00      	nop
    4ce0:	3f22      	subs	r7, #34	@ 0x22
    4ce2:	0000      	movs	r0, r0
    4ce4:	da7a      	bge.n	4ddc <get_int_value@@Base+0x8a4>
    4ce6:	ffff 517e 	vsra.u32	<illegal reg q10.5>, q15, #1
    4cea:	0000      	movs	r0, r0
    4cec:	518e      	str	r6, [r1, r6]
    4cee:	0000      	movs	r0, r0
    4cf0:	3f06      	subs	r7, #6
    4cf2:	0000      	movs	r0, r0
    4cf4:	515a      	str	r2, [r3, r5]
    4cf6:	0000      	movs	r0, r0
    4cf8:	511a      	str	r2, [r3, r4]
    4cfa:	0000      	movs	r0, r0
    4cfc:	b570      	push	{r4, r5, r6, lr}
    4cfe:	6806      	ldr	r6, [r0, #0]
    4d00:	4604      	mov	r4, r0
    4d02:	b17e      	cbz	r6, 4d24 <get_int_value@@Base+0x7ec>
    4d04:	6865      	ldr	r5, [r4, #4]
    4d06:	42b5      	cmp	r5, r6
    4d08:	d008      	beq.n	4d1c <get_int_value@@Base+0x7e4>
    4d0a:	f855 0d10 	ldr.w	r0, [r5, #-16]!
    4d0e:	6801      	ldr	r1, [r0, #0]
    4d10:	4628      	mov	r0, r5
    4d12:	4788      	blx	r1
    4d14:	42ae      	cmp	r6, r5
    4d16:	d1f8      	bne.n	4d0a <get_int_value@@Base+0x7d2>
    4d18:	6820      	ldr	r0, [r4, #0]
    4d1a:	e000      	b.n	4d1e <get_int_value@@Base+0x7e6>
    4d1c:	4630      	mov	r0, r6
    4d1e:	6066      	str	r6, [r4, #4]
    4d20:	f002 ea36 	blx	7190 <__aeabi_memclr@@Base+0x1e8>
    4d24:	4620      	mov	r0, r4
    4d26:	bd70      	pop	{r4, r5, r6, pc}
    4d28:	b5f0      	push	{r4, r5, r6, r7, lr}
    4d2a:	b083      	sub	sp, #12
    4d2c:	4604      	mov	r4, r0
    4d2e:	481c      	ldr	r0, [pc, #112]	@ (4da0 <get_int_value@@Base+0x868>)
    4d30:	2600      	movs	r6, #0
    4d32:	460d      	mov	r5, r1
    4d34:	4478      	add	r0, pc
    4d36:	6807      	ldr	r7, [r0, #0]
    4d38:	6838      	ldr	r0, [r7, #0]
    4d3a:	9002      	str	r0, [sp, #8]
    4d3c:	9601      	str	r6, [sp, #4]
    4d3e:	a801      	add	r0, sp, #4
    4d40:	f002 ea2e 	blx	71a0 <__aeabi_memclr@@Base+0x1f8>
    4d44:	9801      	ldr	r0, [sp, #4]
    4d46:	6801      	ldr	r1, [r0, #0]
    4d48:	6a4a      	ldr	r2, [r1, #36]	@ 0x24
    4d4a:	4629      	mov	r1, r5
    4d4c:	4790      	blx	r2
    4d4e:	b1a0      	cbz	r0, 4d7a <get_int_value@@Base+0x842>
    4d50:	9901      	ldr	r1, [sp, #4]
    4d52:	466e      	mov	r6, sp
    4d54:	462a      	mov	r2, r5
    4d56:	6808      	ldr	r0, [r1, #0]
    4d58:	6a03      	ldr	r3, [r0, #32]
    4d5a:	4630      	mov	r0, r6
    4d5c:	4798      	blx	r3
    4d5e:	4620      	mov	r0, r4
    4d60:	4631      	mov	r1, r6
    4d62:	f001 fbc3 	bl	64ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x300>
    4d66:	9800      	ldr	r0, [sp, #0]
    4d68:	b140      	cbz	r0, 4d7c <get_int_value@@Base+0x844>
    4d6a:	6801      	ldr	r1, [r0, #0]
    4d6c:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    4d70:	4408      	add	r0, r1
    4d72:	4669      	mov	r1, sp
    4d74:	f002 e9c4 	blx	7100 <__aeabi_memclr@@Base+0x158>
    4d78:	e000      	b.n	4d7c <get_int_value@@Base+0x844>
    4d7a:	6026      	str	r6, [r4, #0]
    4d7c:	9801      	ldr	r0, [sp, #4]
    4d7e:	b130      	cbz	r0, 4d8e <get_int_value@@Base+0x856>
    4d80:	6801      	ldr	r1, [r0, #0]
    4d82:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    4d86:	4408      	add	r0, r1
    4d88:	a901      	add	r1, sp, #4
    4d8a:	f002 e9ba 	blx	7100 <__aeabi_memclr@@Base+0x158>
    4d8e:	6838      	ldr	r0, [r7, #0]
    4d90:	9902      	ldr	r1, [sp, #8]
    4d92:	1a40      	subs	r0, r0, r1
    4d94:	d101      	bne.n	4d9a <get_int_value@@Base+0x862>
    4d96:	b003      	add	sp, #12
    4d98:	bdf0      	pop	{r4, r5, r6, r7, pc}
    4d9a:	f002 e97a 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    4d9e:	bf00      	nop
    4da0:	3e3c      	subs	r6, #60	@ 0x3c
    4da2:	0000      	movs	r0, r0
    4da4:	b5b0      	push	{r4, r5, r7, lr}
    4da6:	490b      	ldr	r1, [pc, #44]	@ (4dd4 <get_int_value@@Base+0x89c>)
    4da8:	2500      	movs	r5, #0
    4daa:	4479      	add	r1, pc
    4dac:	600d      	str	r5, [r1, #0]
    4dae:	480a      	ldr	r0, [pc, #40]	@ (4dd8 <get_int_value@@Base+0x8a0>)
    4db0:	4c0a      	ldr	r4, [pc, #40]	@ (4ddc <get_int_value@@Base+0x8a4>)
    4db2:	447c      	add	r4, pc
    4db4:	4478      	add	r0, pc
    4db6:	4622      	mov	r2, r4
    4db8:	f002 e9fa 	blx	71b0 <__aeabi_memclr@@Base+0x208>
    4dbc:	4908      	ldr	r1, [pc, #32]	@ (4de0 <get_int_value@@Base+0x8a8>)
    4dbe:	4622      	mov	r2, r4
    4dc0:	4479      	add	r1, pc
    4dc2:	e9c1 5500 	strd	r5, r5, [r1]
    4dc6:	608d      	str	r5, [r1, #8]
    4dc8:	4806      	ldr	r0, [pc, #24]	@ (4de4 <get_int_value@@Base+0x8ac>)
    4dca:	4478      	add	r0, pc
    4dcc:	e8bd 40b0 	ldmia.w	sp!, {r4, r5, r7, lr}
    4dd0:	f002 b8f6 	b.w	6fc0 <__aeabi_memclr@@Base+0x18>
    4dd4:	503a      	str	r2, [r7, r0]
    4dd6:	0000      	movs	r0, r0
    4dd8:	f8fd ffff 	ldr??.w	pc, [sp, #4095]	@ 0xfff
    4ddc:	5026      	str	r6, [r4, r0]
    4dde:	0000      	movs	r0, r0
    4de0:	5028      	str	r0, [r5, r0]
    4de2:	0000      	movs	r0, r0
    4de4:	f901 ffff 			@ <UNDEFINED> instruction: 0xf901ffff
    4de8:	b580      	push	{r7, lr}
    4dea:	4909      	ldr	r1, [pc, #36]	@ (4e10 <get_int_value@@Base+0x8d8>)
    4dec:	4a09      	ldr	r2, [pc, #36]	@ (4e14 <get_int_value@@Base+0x8dc>)
    4dee:	2003      	movs	r0, #3
    4df0:	2337      	movs	r3, #55	@ 0x37
    4df2:	4479      	add	r1, pc
    4df4:	447a      	add	r2, pc
    4df6:	f002 e974 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4dfa:	f7ff fc1b 	bl	4634 <get_int_value@@Base+0xfc>
    4dfe:	2102      	movs	r1, #2
    4e00:	2800      	cmp	r0, #0
    4e02:	bf08      	it	eq
    4e04:	2101      	moveq	r1, #1
    4e06:	4608      	mov	r0, r1
    4e08:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    4e0c:	f002 b8de 	b.w	6fcc <__aeabi_memclr@@Base+0x24>
    4e10:	e2aa      	b.n	5368 <get_int_value@@Base+0xe30>
    4e12:	ffff df4f 	vqrdmlsh.s<illegal width 64>	<illegal reg q14.5>, <illegal reg q7.5>, d15[0]
    4e16:	ffff b510 	vsli.32	d27, d0, #31
    4e1a:	b082      	sub	sp, #8
    4e1c:	9000      	str	r0, [sp, #0]
    4e1e:	4604      	mov	r4, r0
    4e20:	2007      	movs	r0, #7
    4e22:	234e      	movs	r3, #78	@ 0x4e
    4e24:	490b      	ldr	r1, [pc, #44]	@ (4e54 <get_int_value@@Base+0x91c>)
    4e26:	4a0c      	ldr	r2, [pc, #48]	@ (4e58 <get_int_value@@Base+0x920>)
    4e28:	4479      	add	r1, pc
    4e2a:	447a      	add	r2, pc
    4e2c:	f002 e958 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4e30:	2c01      	cmp	r4, #1
    4e32:	d109      	bne.n	4e48 <get_int_value@@Base+0x910>
    4e34:	4909      	ldr	r1, [pc, #36]	@ (4e5c <get_int_value@@Base+0x924>)
    4e36:	4a0a      	ldr	r2, [pc, #40]	@ (4e60 <get_int_value@@Base+0x928>)
    4e38:	2007      	movs	r0, #7
    4e3a:	2351      	movs	r3, #81	@ 0x51
    4e3c:	4479      	add	r1, pc
    4e3e:	447a      	add	r2, pc
    4e40:	f002 e94e 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4e44:	2001      	movs	r0, #1
    4e46:	e000      	b.n	4e4a <get_int_value@@Base+0x912>
    4e48:	2000      	movs	r0, #0
    4e4a:	b002      	add	sp, #8
    4e4c:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    4e50:	f002 b8c2 	b.w	6fd8 <__aeabi_memclr@@Base+0x30>
    4e54:	e5ca      	b.n	49ec <get_int_value@@Base+0x4b4>
    4e56:	ffff e4d4 	vsri.64	q15, q2, #1
    4e5a:	ffff db7c 			@ <UNDEFINED> instruction: 0xffffdb7c
    4e5e:	ffff e4c0 	vmls.i<illegal width 64>	q15, <illegal reg q15.5>, d0[0]
    4e62:	ffff b580 	vabal.u<illegal width 64>	<illegal reg q13.5>, d31, d0
    4e66:	4907      	ldr	r1, [pc, #28]	@ (4e84 <get_int_value@@Base+0x94c>)
    4e68:	4a07      	ldr	r2, [pc, #28]	@ (4e88 <get_int_value@@Base+0x950>)
    4e6a:	2003      	movs	r0, #3
    4e6c:	2361      	movs	r3, #97	@ 0x61
    4e6e:	4479      	add	r1, pc
    4e70:	447a      	add	r2, pc
    4e72:	f002 e936 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4e76:	f7ff ffb7 	bl	4de8 <get_int_value@@Base+0x8b0>
    4e7a:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    4e7e:	f002 b8b1 	b.w	6fe4 <__aeabi_memclr@@Base+0x3c>
    4e82:	bf00      	nop
    4e84:	e22e      	b.n	52e4 <get_int_value@@Base+0xdac>
    4e86:	ffff e364 			@ <UNDEFINED> instruction: 0xffffe364
    4e8a:	ffff b510 	vsli.32	d27, d0, #31
    4e8e:	b082      	sub	sp, #8
    4e90:	e9cd 0100 	strd	r0, r1, [sp]
    4e94:	4604      	mov	r4, r0
    4e96:	2003      	movs	r0, #3
    4e98:	2382      	movs	r3, #130	@ 0x82
    4e9a:	4912      	ldr	r1, [pc, #72]	@ (4ee4 <get_int_value@@Base+0x9ac>)
    4e9c:	4a12      	ldr	r2, [pc, #72]	@ (4ee8 <get_int_value@@Base+0x9b0>)
    4e9e:	4479      	add	r1, pc
    4ea0:	447a      	add	r2, pc
    4ea2:	f002 e91e 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4ea6:	f002 e9a4 	blx	71f0 <__aeabi_memclr@@Base+0x248>
    4eaa:	b108      	cbz	r0, 4eb0 <get_int_value@@Base+0x978>
    4eac:	b002      	add	sp, #8
    4eae:	bd10      	pop	{r4, pc}
    4eb0:	480e      	ldr	r0, [pc, #56]	@ (4eec <get_int_value@@Base+0x9b4>)
    4eb2:	4478      	add	r0, pc
    4eb4:	6800      	ldr	r0, [r0, #0]
    4eb6:	6800      	ldr	r0, [r0, #0]
    4eb8:	b168      	cbz	r0, 4ed6 <get_int_value@@Base+0x99e>
    4eba:	9000      	str	r0, [sp, #0]
    4ebc:	2003      	movs	r0, #3
    4ebe:	238c      	movs	r3, #140	@ 0x8c
    4ec0:	490b      	ldr	r1, [pc, #44]	@ (4ef0 <get_int_value@@Base+0x9b8>)
    4ec2:	4a0c      	ldr	r2, [pc, #48]	@ (4ef4 <get_int_value@@Base+0x9bc>)
    4ec4:	4479      	add	r1, pc
    4ec6:	447a      	add	r2, pc
    4ec8:	f002 e90a 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4ecc:	b002      	add	sp, #8
    4ece:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    4ed2:	f002 b88d 	b.w	6ff0 <__aeabi_memclr@@Base+0x48>
    4ed6:	4620      	mov	r0, r4
    4ed8:	b002      	add	sp, #8
    4eda:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    4ede:	f002 b88d 	b.w	6ffc <__aeabi_memclr@@Base+0x54>
    4ee2:	bf00      	nop
    4ee4:	ddb7      	ble.n	4e56 <get_int_value@@Base+0x91e>
    4ee6:	ffff e342 			@ <UNDEFINED> instruction: 0xffffe342
    4eea:	ffff 3cca 	vqdmulh.s<illegal width 64>	<illegal reg q9.5>, <illegal reg q15.5>, d10[0]
    4eee:	0000      	movs	r0, r0
    4ef0:	dfea      	svc	234	@ 0xea
    4ef2:	ffff e31c 	vrsra.u32	d30, d12, #1
    4ef6:	ffff b510 	vsli.32	d27, d0, #31
    4efa:	490b      	ldr	r1, [pc, #44]	@ (4f28 <get_int_value@@Base+0x9f0>)
    4efc:	4604      	mov	r4, r0
    4efe:	2003      	movs	r0, #3
    4f00:	4622      	mov	r2, r4
    4f02:	4479      	add	r1, pc
    4f04:	f002 e8ec 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4f08:	2c05      	cmp	r4, #5
    4f0a:	d804      	bhi.n	4f16 <get_int_value@@Base+0x9de>
    4f0c:	4807      	ldr	r0, [pc, #28]	@ (4f2c <get_int_value@@Base+0x9f4>)
    4f0e:	4478      	add	r0, pc
    4f10:	f850 0024 	ldr.w	r0, [r0, r4, lsl #2]
    4f14:	e003      	b.n	4f1e <get_int_value@@Base+0x9e6>
    4f16:	f64f 60dc 	movw	r0, #65244	@ 0xfedc
    4f1a:	f2c4 3021 	movt	r0, #17185	@ 0x4321
    4f1e:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    4f22:	f002 b871 	b.w	7008 <__aeabi_memclr@@Base+0x60>
    4f26:	bf00      	nop
    4f28:	e1ec      	b.n	5304 <get_int_value@@Base+0xdcc>
    4f2a:	ffff e55a 	vsli.32	q15, q5, #31
    4f2e:	ffff b570 	vsli.32	<illegal reg q13.5>, q8, #31
    4f32:	2001      	movs	r0, #1
    4f34:	f7ff ff70 	bl	4e18 <get_int_value@@Base+0x8e0>
    4f38:	4823      	ldr	r0, [pc, #140]	@ (4fc8 <get_int_value@@Base+0xa90>)
    4f3a:	2100      	movs	r1, #0
    4f3c:	4478      	add	r0, pc
    4f3e:	6800      	ldr	r0, [r0, #0]
    4f40:	f002 e976 	blx	7230 <__aeabi_memclr@@Base+0x288>
    4f44:	2000      	movs	r0, #0
    4f46:	2100      	movs	r1, #0
    4f48:	f06f 0213 	mvn.w	r2, #19
    4f4c:	f002 e978 	blx	7240 <__aeabi_memclr@@Base+0x298>
    4f50:	481e      	ldr	r0, [pc, #120]	@ (4fcc <get_int_value@@Base+0xa94>)
    4f52:	491f      	ldr	r1, [pc, #124]	@ (4fd0 <get_int_value@@Base+0xa98>)
    4f54:	4478      	add	r0, pc
    4f56:	4479      	add	r1, pc
    4f58:	f002 e97a 	blx	7250 <__aeabi_memclr@@Base+0x2a8>
    4f5c:	b178      	cbz	r0, 4f7e <get_int_value@@Base+0xa46>
    4f5e:	4604      	mov	r4, r0
    4f60:	481c      	ldr	r0, [pc, #112]	@ (4fd4 <get_int_value@@Base+0xa9c>)
    4f62:	4621      	mov	r1, r4
    4f64:	4478      	add	r0, pc
    4f66:	f002 e97c 	blx	7260 <__aeabi_memclr@@Base+0x2b8>
    4f6a:	3001      	adds	r0, #1
    4f6c:	d104      	bne.n	4f78 <get_int_value@@Base+0xa40>
    4f6e:	491a      	ldr	r1, [pc, #104]	@ (4fd8 <get_int_value@@Base+0xaa0>)
    4f70:	2003      	movs	r0, #3
    4f72:	4479      	add	r1, pc
    4f74:	f002 e8b4 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4f78:	4620      	mov	r0, r4
    4f7a:	f002 e97a 	blx	7270 <__aeabi_memclr@@Base+0x2c8>
    4f7e:	f000 fbf7 	bl	5770 <get_int_value@@Base+0x1238>
    4f82:	f7ff fba7 	bl	46d4 <get_int_value@@Base+0x19c>
    4f86:	4915      	ldr	r1, [pc, #84]	@ (4fdc <get_int_value@@Base+0xaa4>)
    4f88:	2003      	movs	r0, #3
    4f8a:	4479      	add	r1, pc
    4f8c:	f002 e8a8 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4f90:	f7ff ff68 	bl	4e64 <get_int_value@@Base+0x92c>
    4f94:	f000 fd7c 	bl	5a90 <get_int_value@@Base+0x1558>
    4f98:	4e11      	ldr	r6, [pc, #68]	@ (4fe0 <get_int_value@@Base+0xaa8>)
    4f9a:	4d12      	ldr	r5, [pc, #72]	@ (4fe4 <get_int_value@@Base+0xaac>)
    4f9c:	2400      	movs	r4, #0
    4f9e:	447e      	add	r6, pc
    4fa0:	447d      	add	r5, pc
    4fa2:	f856 3024 	ldr.w	r3, [r6, r4, lsl #2]
    4fa6:	2003      	movs	r0, #3
    4fa8:	4629      	mov	r1, r5
    4faa:	4622      	mov	r2, r4
    4fac:	f002 e898 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    4fb0:	2c00      	cmp	r4, #0
    4fb2:	f04f 0401 	mov.w	r4, #1
    4fb6:	d0f4      	beq.n	4fa2 <get_int_value@@Base+0xa6a>
    4fb8:	480b      	ldr	r0, [pc, #44]	@ (4fe8 <get_int_value@@Base+0xab0>)
    4fba:	2102      	movs	r1, #2
    4fbc:	4478      	add	r0, pc
    4fbe:	f000 f95d 	bl	527c <get_int_value@@Base+0xd44>
    4fc2:	2000      	movs	r0, #0
    4fc4:	bd70      	pop	{r4, r5, r6, pc}
    4fc6:	bf00      	nop
    4fc8:	3c44      	subs	r4, #68	@ 0x44
    4fca:	0000      	movs	r0, r0
    4fcc:	dfa6      	svc	166	@ 0xa6
    4fce:	ffff dcc0 	vqdmulh.s<illegal width 64>	<illegal reg q14.5>, <illegal reg q15.5>, d0[0]
    4fd2:	ffff de98 			@ <UNDEFINED> instruction: 0xffffde98
    4fd6:	ffff d95c 	vqrshrn.u64	d29, q6, #1
    4fda:	ffff df89 			@ <UNDEFINED> instruction: 0xffffdf89
    4fde:	ffff 4dde 			@ <UNDEFINED> instruction: 0xffff4dde
    4fe2:	0000      	movs	r0, r0
    4fe4:	d86c      	bhi.n	50c0 <get_int_value@@Base+0xb88>
    4fe6:	ffff 4dc0 	vqrdmulh.s<illegal width 64>	q10, <illegal reg q15.5>, d0[0]
    4fea:	0000      	movs	r0, r0
    4fec:	b5b0      	push	{r4, r5, r7, lr}
    4fee:	b08a      	sub	sp, #40	@ 0x28
    4ff0:	481a      	ldr	r0, [pc, #104]	@ (505c <get_int_value@@Base+0xb24>)
    4ff2:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    4ff6:	4478      	add	r0, pc
    4ff8:	6805      	ldr	r5, [r0, #0]
    4ffa:	6828      	ldr	r0, [r5, #0]
    4ffc:	9009      	str	r0, [sp, #36]	@ 0x24
    4ffe:	ac02      	add	r4, sp, #8
    5000:	2014      	movs	r0, #20
    5002:	4621      	mov	r1, r4
    5004:	f941 0ac0 	vst1.64	{d16-d17}, [r1], r0
    5008:	2000      	movs	r0, #0
    500a:	6008      	str	r0, [r1, #0]
    500c:	9006      	str	r0, [sp, #24]
    500e:	9001      	str	r0, [sp, #4]
    5010:	2100      	movs	r1, #0
    5012:	4813      	ldr	r0, [pc, #76]	@ (5060 <get_int_value@@Base+0xb28>)
    5014:	4478      	add	r0, pc
    5016:	f002 e90c 	blx	7230 <__aeabi_memclr@@Base+0x288>
    501a:	4812      	ldr	r0, [pc, #72]	@ (5064 <get_int_value@@Base+0xb2c>)
    501c:	2100      	movs	r1, #0
    501e:	4478      	add	r0, pc
    5020:	f002 e92e 	blx	7280 <__aeabi_memclr@@Base+0x2d8>
    5024:	4620      	mov	r0, r4
    5026:	f002 e934 	blx	7290 <__aeabi_memclr@@Base+0x2e8>
    502a:	a801      	add	r0, sp, #4
    502c:	4a0e      	ldr	r2, [pc, #56]	@ (5068 <get_int_value@@Base+0xb30>)
    502e:	4621      	mov	r1, r4
    5030:	2300      	movs	r3, #0
    5032:	447a      	add	r2, pc
    5034:	f002 e934 	blx	72a0 <__aeabi_memclr@@Base+0x2f8>
    5038:	b138      	cbz	r0, 504a <get_int_value@@Base+0xb12>
    503a:	490c      	ldr	r1, [pc, #48]	@ (506c <get_int_value@@Base+0xb34>)
    503c:	2003      	movs	r0, #3
    503e:	4479      	add	r1, pc
    5040:	f002 e84e 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5044:	2002      	movs	r0, #2
    5046:	f7ff ff57 	bl	4ef8 <get_int_value@@Base+0x9c0>
    504a:	6828      	ldr	r0, [r5, #0]
    504c:	9909      	ldr	r1, [sp, #36]	@ 0x24
    504e:	1a40      	subs	r0, r0, r1
    5050:	d101      	bne.n	5056 <get_int_value@@Base+0xb1e>
    5052:	b00a      	add	sp, #40	@ 0x28
    5054:	bdb0      	pop	{r4, r5, r7, pc}
    5056:	f002 e81c 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    505a:	bf00      	nop
    505c:	3b7a      	subs	r3, #122	@ 0x7a
    505e:	0000      	movs	r0, r0
    5060:	4dec      	ldr	r5, [pc, #944]	@ (5414 <get_int_value@@Base+0xedc>)
    5062:	0000      	movs	r0, r0
    5064:	4dde      	ldr	r5, [pc, #888]	@ (53e0 <get_int_value@@Base+0xea8>)
    5066:	0000      	movs	r0, r0
    5068:	003b      	movs	r3, r7
    506a:	0000      	movs	r0, r0
    506c:	dbda      	blt.n	5024 <get_int_value@@Base+0xaec>
    506e:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    5072:	4ff0      	ldr	r7, [pc, #960]	@ (5434 <get_int_value@@Base+0xefc>)
    5074:	b089      	sub	sp, #36	@ 0x24
    5076:	2000      	movs	r0, #0
    5078:	e9cd 0006 	strd	r0, r0, [sp, #24]
    507c:	4840      	ldr	r0, [pc, #256]	@ (5180 <get_int_value@@Base+0xc48>)
    507e:	4478      	add	r0, pc
    5080:	9003      	str	r0, [sp, #12]
    5082:	4840      	ldr	r0, [pc, #256]	@ (5184 <get_int_value@@Base+0xc4c>)
    5084:	4478      	add	r0, pc
    5086:	9002      	str	r0, [sp, #8]
    5088:	483f      	ldr	r0, [pc, #252]	@ (5188 <get_int_value@@Base+0xc50>)
    508a:	4478      	add	r0, pc
    508c:	9001      	str	r0, [sp, #4]
    508e:	4e3f      	ldr	r6, [pc, #252]	@ (518c <get_int_value@@Base+0xc54>)
    5090:	4d3f      	ldr	r5, [pc, #252]	@ (5190 <get_int_value@@Base+0xc58>)
    5092:	4840      	ldr	r0, [pc, #256]	@ (5194 <get_int_value@@Base+0xc5c>)
    5094:	4478      	add	r0, pc
    5096:	447e      	add	r6, pc
    5098:	447d      	add	r5, pc
    509a:	9005      	str	r0, [sp, #20]
    509c:	483e      	ldr	r0, [pc, #248]	@ (5198 <get_int_value@@Base+0xc60>)
    509e:	4478      	add	r0, pc
    50a0:	f8d0 b000 	ldr.w	fp, [r0]
    50a4:	483d      	ldr	r0, [pc, #244]	@ (519c <get_int_value@@Base+0xc64>)
    50a6:	4478      	add	r0, pc
    50a8:	f8d0 8000 	ldr.w	r8, [r0]
    50ac:	483c      	ldr	r0, [pc, #240]	@ (51a0 <get_int_value@@Base+0xc68>)
    50ae:	4478      	add	r0, pc
    50b0:	9004      	str	r0, [sp, #16]
    50b2:	483c      	ldr	r0, [pc, #240]	@ (51a4 <get_int_value@@Base+0xc6c>)
    50b4:	4478      	add	r0, pc
    50b6:	4681      	mov	r9, r0
    50b8:	483b      	ldr	r0, [pc, #236]	@ (51a8 <get_int_value@@Base+0xc70>)
    50ba:	4478      	add	r0, pc
    50bc:	4682      	mov	sl, r0
    50be:	9c03      	ldr	r4, [sp, #12]
    50c0:	4620      	mov	r0, r4
    50c2:	f002 e856 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    50c6:	9802      	ldr	r0, [sp, #8]
    50c8:	4621      	mov	r1, r4
    50ca:	f002 e8f2 	blx	72b0 <__aeabi_memclr@@Base+0x308>
    50ce:	a806      	add	r0, sp, #24
    50d0:	2100      	movs	r1, #0
    50d2:	f002 e80e 	blx	70f0 <__aeabi_memclr@@Base+0x148>
    50d6:	9901      	ldr	r1, [sp, #4]
    50d8:	2003      	movs	r0, #3
    50da:	f002 e802 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    50de:	4620      	mov	r0, r4
    50e0:	f002 e84e 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    50e4:	7830      	ldrb	r0, [r6, #0]
    50e6:	2801      	cmp	r0, #1
    50e8:	d138      	bne.n	515c <get_int_value@@Base+0xc24>
    50ea:	e9dd 7406 	ldrd	r7, r4, [sp, #24]
    50ee:	f248 60a0 	movw	r0, #34464	@ 0x86a0
    50f2:	f2c0 0001 	movt	r0, #1
    50f6:	f002 e8e4 	blx	72c0 <__aeabi_memclr@@Base+0x318>
    50fa:	4638      	mov	r0, r7
    50fc:	4621      	mov	r1, r4
    50fe:	f44f 72fa 	mov.w	r2, #500	@ 0x1f4
    5102:	f7ff faa9 	bl	4658 <get_int_value@@Base+0x120>
    5106:	7028      	strb	r0, [r5, #0]
    5108:	b1d0      	cbz	r0, 5140 <get_int_value@@Base+0xc08>
    510a:	9905      	ldr	r1, [sp, #20]
    510c:	2003      	movs	r0, #3
    510e:	f001 efe8 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5112:	f8db 0000 	ldr.w	r0, [fp]
    5116:	f000 fc5f 	bl	59d8 <get_int_value@@Base+0x14a0>
    511a:	b1a8      	cbz	r0, 5148 <get_int_value@@Base+0xc10>
    511c:	2000      	movs	r0, #0
    511e:	f8c8 0000 	str.w	r0, [r8]
    5122:	9804      	ldr	r0, [sp, #16]
    5124:	6801      	ldr	r1, [r0, #0]
    5126:	f8d9 0000 	ldr.w	r0, [r9]
    512a:	6800      	ldr	r0, [r0, #0]
    512c:	f002 e8d0 	blx	72d0 <__aeabi_memclr@@Base+0x328>
    5130:	2000      	movs	r0, #0
    5132:	f7ff fee1 	bl	4ef8 <get_int_value@@Base+0x9c0>
    5136:	2101      	movs	r1, #1
    5138:	f88a 1000 	strb.w	r1, [sl]
    513c:	f000 fbb0 	bl	58a0 <get_int_value@@Base+0x1368>
    5140:	7830      	ldrb	r0, [r6, #0]
    5142:	2800      	cmp	r0, #0
    5144:	d1d3      	bne.n	50ee <get_int_value@@Base+0xbb6>
    5146:	e009      	b.n	515c <get_int_value@@Base+0xc24>
    5148:	2001      	movs	r0, #1
    514a:	f8db 2000 	ldr.w	r2, [fp]
    514e:	f8c8 0000 	str.w	r0, [r8]
    5152:	2003      	movs	r0, #3
    5154:	4916      	ldr	r1, [pc, #88]	@ (51b0 <get_int_value@@Base+0xc78>)
    5156:	4479      	add	r1, pc
    5158:	f001 efc2 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    515c:	7828      	ldrb	r0, [r5, #0]
    515e:	b910      	cbnz	r0, 5166 <get_int_value@@Base+0xc2e>
    5160:	2000      	movs	r0, #0
    5162:	f8c8 0000 	str.w	r0, [r8]
    5166:	4650      	mov	r0, sl
    5168:	f89a 0000 	ldrb.w	r0, [sl]
    516c:	b910      	cbnz	r0, 5174 <get_int_value@@Base+0xc3c>
    516e:	2008      	movs	r0, #8
    5170:	f000 fc1a 	bl	59a8 <get_int_value@@Base+0x1470>
    5174:	490d      	ldr	r1, [pc, #52]	@ (51ac <get_int_value@@Base+0xc74>)
    5176:	2003      	movs	r0, #3
    5178:	4479      	add	r1, pc
    517a:	f001 efb2 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    517e:	e79e      	b.n	50be <get_int_value@@Base+0xb86>
    5180:	4d82      	ldr	r5, [pc, #520]	@ (538c <get_int_value@@Base+0xe54>)
    5182:	0000      	movs	r0, r0
    5184:	4d78      	ldr	r5, [pc, #480]	@ (5368 <get_int_value@@Base+0xe30>)
    5186:	0000      	movs	r0, r0
    5188:	e1d6      	b.n	5538 <get_int_value@@Base+0x1000>
    518a:	ffff 4d7e 	vcvt.u16.f16	q10, q15, #1
    518e:	0000      	movs	r0, r0
    5190:	4d7e      	ldr	r5, [pc, #504]	@ (538c <get_int_value@@Base+0xe54>)
    5192:	0000      	movs	r0, r0
    5194:	e1f8      	b.n	5588 <get_int_value@@Base+0x1050>
    5196:	ffff 3ae6 	vtbx.8	d19, {d31-<overflow reg d33}, d22
    519a:	0000      	movs	r0, r0
    519c:	3ad6      	subs	r2, #214	@ 0xd6
    519e:	0000      	movs	r0, r0
    51a0:	4d62      	ldr	r5, [pc, #392]	@ (532c <get_int_value@@Base+0xdf4>)
    51a2:	0000      	movs	r0, r0
    51a4:	4d58      	ldr	r5, [pc, #352]	@ (5308 <get_int_value@@Base+0xdd0>)
    51a6:	0000      	movs	r0, r0
    51a8:	4d5b      	ldr	r5, [pc, #364]	@ (5318 <get_int_value@@Base+0xde0>)
    51aa:	0000      	movs	r0, r0
    51ac:	df4c      	svc	76	@ 0x4c
    51ae:	ffff dcaa 	vmull.u<illegal width 64>	<illegal reg q14.5>, d31, d26
    51b2:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    51b6:	4ff0      	ldr	r7, [pc, #960]	@ (5578 <get_int_value@@Base+0x1040>)
    51b8:	b081      	sub	sp, #4
    51ba:	4680      	mov	r8, r0
    51bc:	482a      	ldr	r0, [pc, #168]	@ (5268 <get_int_value@@Base+0xd30>)
    51be:	4478      	add	r0, pc
    51c0:	6806      	ldr	r6, [r0, #0]
    51c2:	2e02      	cmp	r6, #2
    51c4:	db1c      	blt.n	5200 <get_int_value@@Base+0xcc8>
    51c6:	4682      	mov	sl, r0
    51c8:	f06f 0007 	mvn.w	r0, #7
    51cc:	2700      	movs	r7, #0
    51ce:	eb00 0586 	add.w	r5, r0, r6, lsl #2
    51d2:	f06f 000f 	mvn.w	r0, #15
    51d6:	eb00 04c6 	add.w	r4, r0, r6, lsl #3
    51da:	4824      	ldr	r0, [pc, #144]	@ (526c <get_int_value@@Base+0xd34>)
    51dc:	4478      	add	r0, pc
    51de:	4683      	mov	fp, r0
    51e0:	6800      	ldr	r0, [r0, #0]
    51e2:	f100 0904 	add.w	r9, r0, #4
    51e6:	f859 0027 	ldr.w	r0, [r9, r7, lsl #2]
    51ea:	4641      	mov	r1, r8
    51ec:	f002 e878 	blx	72e0 <__aeabi_memclr@@Base+0x338>
    51f0:	b178      	cbz	r0, 5212 <get_int_value@@Base+0xcda>
    51f2:	1c78      	adds	r0, r7, #1
    51f4:	1cb9      	adds	r1, r7, #2
    51f6:	3d04      	subs	r5, #4
    51f8:	3c08      	subs	r4, #8
    51fa:	428e      	cmp	r6, r1
    51fc:	4607      	mov	r7, r0
    51fe:	dcf2      	bgt.n	51e6 <get_int_value@@Base+0xcae>
    5200:	491d      	ldr	r1, [pc, #116]	@ (5278 <get_int_value@@Base+0xd40>)
    5202:	2003      	movs	r0, #3
    5204:	4642      	mov	r2, r8
    5206:	4479      	add	r1, pc
    5208:	f001 ef6a 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    520c:	f04f 30ff 	mov.w	r0, #4294967295	@ 0xffffffff
    5210:	e027      	b.n	5262 <get_int_value@@Base+0xd2a>
    5212:	4917      	ldr	r1, [pc, #92]	@ (5270 <get_int_value@@Base+0xd38>)
    5214:	1c7a      	adds	r2, r7, #1
    5216:	2003      	movs	r0, #3
    5218:	4643      	mov	r3, r8
    521a:	4479      	add	r1, pc
    521c:	f001 ef60 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5220:	f8db 0000 	ldr.w	r0, [fp]
    5224:	eb00 0087 	add.w	r0, r0, r7, lsl #2
    5228:	6840      	ldr	r0, [r0, #4]
    522a:	f002 e862 	blx	72f0 <__aeabi_memclr@@Base+0x348>
    522e:	f8db 0000 	ldr.w	r0, [fp]
    5232:	462a      	mov	r2, r5
    5234:	eb00 0187 	add.w	r1, r0, r7, lsl #2
    5238:	1d08      	adds	r0, r1, #4
    523a:	3108      	adds	r1, #8
    523c:	f001 eeaa 	blx	6f94 <__aeabi_memmove@@Base>
    5240:	480c      	ldr	r0, [pc, #48]	@ (5274 <get_int_value@@Base+0xd3c>)
    5242:	4622      	mov	r2, r4
    5244:	4478      	add	r0, pc
    5246:	6800      	ldr	r0, [r0, #0]
    5248:	eb00 01c7 	add.w	r1, r0, r7, lsl #3
    524c:	f101 0008 	add.w	r0, r1, #8
    5250:	3110      	adds	r1, #16
    5252:	f001 eea0 	blx	6f94 <__aeabi_memmove@@Base>
    5256:	f8da 0000 	ldr.w	r0, [sl]
    525a:	3801      	subs	r0, #1
    525c:	f8ca 0000 	str.w	r0, [sl]
    5260:	2000      	movs	r0, #0
    5262:	b001      	add	sp, #4
    5264:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    5268:	4c46      	ldr	r4, [pc, #280]	@ (5384 <get_int_value@@Base+0xe4c>)
    526a:	0000      	movs	r0, r0
    526c:	4c2c      	ldr	r4, [pc, #176]	@ (5320 <get_int_value@@Base+0xde8>)
    526e:	0000      	movs	r0, r0
    5270:	d8cc      	bhi.n	520c <get_int_value@@Base+0xcd4>
    5272:	ffff 4bc8 	vtbx.8	d20, {d31-<overflow reg d34}, d8
    5276:	0000      	movs	r0, r0
    5278:	ddef      	ble.n	525a <get_int_value@@Base+0xd22>
    527a:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    527e:	4ff0      	ldr	r7, [pc, #960]	@ (5640 <get_int_value@@Base+0x1108>)
    5280:	f5ad 5d91 	sub.w	sp, sp, #4640	@ 0x1220
    5284:	b085      	sub	sp, #20
    5286:	9105      	str	r1, [sp, #20]
    5288:	4682      	mov	sl, r0
    528a:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    528e:	a808      	add	r0, sp, #32
    5290:	f940 0acf 	vst1.64	{d16-d17}, [r0]
    5294:	f7ff feaa 	bl	4fec <get_int_value@@Base+0xab4>
    5298:	4db0      	ldr	r5, [pc, #704]	@ (555c <get_int_value@@Base+0x1024>)
    529a:	2401      	movs	r4, #1
    529c:	2001      	movs	r0, #1
    529e:	2108      	movs	r1, #8
    52a0:	447d      	add	r5, pc
    52a2:	602c      	str	r4, [r5, #0]
    52a4:	f002 e82c 	blx	7300 <__aeabi_memclr@@Base+0x358>
    52a8:	4ead      	ldr	r6, [pc, #692]	@ (5560 <get_int_value@@Base+0x1028>)
    52aa:	447e      	add	r6, pc
    52ac:	6030      	str	r0, [r6, #0]
    52ae:	f002 e830 	blx	7310 <__aeabi_memclr@@Base+0x368>
    52b2:	6831      	ldr	r1, [r6, #0]
    52b4:	f44f 7240 	mov.w	r2, #768	@ 0x300
    52b8:	46b3      	mov	fp, r6
    52ba:	6008      	str	r0, [r1, #0]
    52bc:	808c      	strh	r4, [r1, #4]
    52be:	49a9      	ldr	r1, [pc, #676]	@ (5564 <get_int_value@@Base+0x102c>)
    52c0:	4479      	add	r1, pc
    52c2:	f002 e82e 	blx	7320 <__aeabi_memclr@@Base+0x378>
    52c6:	49a8      	ldr	r1, [pc, #672]	@ (5568 <get_int_value@@Base+0x1030>)
    52c8:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    52cc:	4479      	add	r1, pc
    52ce:	6008      	str	r0, [r1, #0]
    52d0:	dc0f      	bgt.n	52f2 <get_int_value@@Base+0xdba>
    52d2:	f002 e82e 	blx	7330 <__aeabi_memclr@@Base+0x388>
    52d6:	6800      	ldr	r0, [r0, #0]
    52d8:	f002 e832 	blx	7340 <__aeabi_memclr@@Base+0x398>
    52dc:	49a3      	ldr	r1, [pc, #652]	@ (556c <get_int_value@@Base+0x1034>)
    52de:	4aa4      	ldr	r2, [pc, #656]	@ (5570 <get_int_value@@Base+0x1038>)
    52e0:	4603      	mov	r3, r0
    52e2:	2003      	movs	r0, #3
    52e4:	4479      	add	r1, pc
    52e6:	447a      	add	r2, pc
    52e8:	f001 eefa 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    52ec:	2002      	movs	r0, #2
    52ee:	f7ff fe03 	bl	4ef8 <get_int_value@@Base+0x9c0>
    52f2:	ae8c      	add	r6, sp, #560	@ 0x230
    52f4:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    52f8:	4630      	mov	r0, r6
    52fa:	f001 ee56 	blx	6fa8 <__aeabi_memclr@@Base>
    52fe:	489d      	ldr	r0, [pc, #628]	@ (5574 <get_int_value@@Base+0x103c>)
    5300:	4478      	add	r0, pc
    5302:	f002 e826 	blx	7350 <__aeabi_memclr@@Base+0x3a8>
    5306:	2800      	cmp	r0, #0
    5308:	f8cd a00c 	str.w	sl, [sp, #12]
    530c:	9507      	str	r5, [sp, #28]
    530e:	d050      	beq.n	53b2 <get_int_value@@Base+0xe7a>
    5310:	4680      	mov	r8, r0
    5312:	200b      	movs	r0, #11
    5314:	f640 72ff 	movw	r2, #4095	@ 0xfff
    5318:	f44f 5380 	mov.w	r3, #4096	@ 0x1000
    531c:	f640 74ff 	movw	r4, #4095	@ 0xfff
    5320:	9000      	str	r0, [sp, #0]
    5322:	4630      	mov	r0, r6
    5324:	4994      	ldr	r1, [pc, #592]	@ (5578 <get_int_value@@Base+0x1040>)
    5326:	4479      	add	r1, pc
    5328:	f002 e81a 	blx	7360 <__aeabi_memclr@@Base+0x3b8>
    532c:	2000      	movs	r0, #0
    532e:	f50d 5e80 	add.w	lr, sp, #4096	@ 0x1000
    5332:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    5336:	f88e 022f 	strb.w	r0, [lr, #559]	@ 0x22f
    533a:	4630      	mov	r0, r6
    533c:	f002 e818 	blx	7370 <__aeabi_memclr@@Base+0x3c8>
    5340:	eb06 0a00 	add.w	sl, r6, r0
    5344:	202f      	movs	r0, #47	@ 0x2f
    5346:	f80a 0b01 	strb.w	r0, [sl], #1
    534a:	4640      	mov	r0, r8
    534c:	f002 e818 	blx	7380 <__aeabi_memclr@@Base+0x3d8>
    5350:	b340      	cbz	r0, 53a4 <get_int_value@@Base+0xe6c>
    5352:	af8c      	add	r7, sp, #560	@ 0x230
    5354:	4e89      	ldr	r6, [pc, #548]	@ (557c <get_int_value@@Base+0x1044>)
    5356:	447e      	add	r6, pc
    5358:	4605      	mov	r5, r0
    535a:	f815 1f13 	ldrb.w	r1, [r5, #19]!
    535e:	292e      	cmp	r1, #46	@ 0x2e
    5360:	d107      	bne.n	5372 <get_int_value@@Base+0xe3a>
    5362:	7d01      	ldrb	r1, [r0, #20]
    5364:	b1c9      	cbz	r1, 539a <get_int_value@@Base+0xe62>
    5366:	292e      	cmp	r1, #46	@ 0x2e
    5368:	bf08      	it	eq
    536a:	7d40      	ldrbeq	r0, [r0, #21]
    536c:	bf08      	it	eq
    536e:	2800      	cmpeq	r0, #0
    5370:	d013      	beq.n	539a <get_int_value@@Base+0xe62>
    5372:	4638      	mov	r0, r7
    5374:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    5378:	f001 effa 	blx	7370 <__aeabi_memclr@@Base+0x3c8>
    537c:	1a22      	subs	r2, r4, r0
    537e:	4650      	mov	r0, sl
    5380:	4629      	mov	r1, r5
    5382:	f002 e806 	blx	7390 <__aeabi_memclr@@Base+0x3e8>
    5386:	4a87      	ldr	r2, [pc, #540]	@ (55a4 <get_int_value@@Base+0x106c>)
    5388:	2003      	movs	r0, #3
    538a:	4631      	mov	r1, r6
    538c:	463b      	mov	r3, r7
    538e:	447a      	add	r2, pc
    5390:	f001 eea6 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5394:	4638      	mov	r0, r7
    5396:	f000 f907 	bl	55a8 <get_int_value@@Base+0x1070>
    539a:	4640      	mov	r0, r8
    539c:	f001 eff0 	blx	7380 <__aeabi_memclr@@Base+0x3d8>
    53a0:	2800      	cmp	r0, #0
    53a2:	d1d9      	bne.n	5358 <get_int_value@@Base+0xe20>
    53a4:	4640      	mov	r0, r8
    53a6:	f001 effc 	blx	73a0 <__aeabi_memclr@@Base+0x3f8>
    53aa:	f8dd a00c 	ldr.w	sl, [sp, #12]
    53ae:	9d07      	ldr	r5, [sp, #28]
    53b0:	e009      	b.n	53c6 <get_int_value@@Base+0xe8e>
    53b2:	4973      	ldr	r1, [pc, #460]	@ (5580 <get_int_value@@Base+0x1048>)
    53b4:	4a73      	ldr	r2, [pc, #460]	@ (5584 <get_int_value@@Base+0x104c>)
    53b6:	2003      	movs	r0, #3
    53b8:	4479      	add	r1, pc
    53ba:	447a      	add	r2, pc
    53bc:	f001 ee90 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    53c0:	2002      	movs	r0, #2
    53c2:	f7ff fd99 	bl	4ef8 <get_int_value@@Base+0x9c0>
    53c6:	6829      	ldr	r1, [r5, #0]
    53c8:	486f      	ldr	r0, [pc, #444]	@ (5588 <get_int_value@@Base+0x1050>)
    53ca:	f10d 0820 	add.w	r8, sp, #32
    53ce:	4478      	add	r0, pc
    53d0:	9004      	str	r0, [sp, #16]
    53d2:	486e      	ldr	r0, [pc, #440]	@ (558c <get_int_value@@Base+0x1054>)
    53d4:	4478      	add	r0, pc
    53d6:	9006      	str	r0, [sp, #24]
    53d8:	486d      	ldr	r0, [pc, #436]	@ (5590 <get_int_value@@Base+0x1058>)
    53da:	4478      	add	r0, pc
    53dc:	4681      	mov	r9, r0
    53de:	f8db 0000 	ldr.w	r0, [fp]
    53e2:	f04f 32ff 	mov.w	r2, #4294967295	@ 0xffffffff
    53e6:	465c      	mov	r4, fp
    53e8:	f001 efe2 	blx	73b0 <__aeabi_memclr@@Base+0x408>
    53ec:	f8db 0000 	ldr.w	r0, [fp]
    53f0:	88c1      	ldrh	r1, [r0, #6]
    53f2:	07c9      	lsls	r1, r1, #31
    53f4:	d067      	beq.n	54c6 <get_int_value@@Base+0xf8e>
    53f6:	6805      	ldr	r5, [r0, #0]
    53f8:	ac8c      	add	r4, sp, #560	@ 0x230
    53fa:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    53fe:	4646      	mov	r6, r8
    5400:	4620      	mov	r0, r4
    5402:	f001 edd2 	blx	6fa8 <__aeabi_memclr@@Base>
    5406:	af0c      	add	r7, sp, #48	@ 0x30
    5408:	f44f 7100 	mov.w	r1, #512	@ 0x200
    540c:	4638      	mov	r0, r7
    540e:	f001 edcc 	blx	6fa8 <__aeabi_memclr@@Base>
    5412:	4628      	mov	r0, r5
    5414:	4639      	mov	r1, r7
    5416:	f44f 7200 	mov.w	r2, #512	@ 0x200
    541a:	f001 ee4a 	blx	70b0 <__aeabi_memclr@@Base+0x108>
    541e:	280f      	cmp	r0, #15
    5420:	dc0d      	bgt.n	543e <get_int_value@@Base+0xf06>
    5422:	f001 ef86 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5426:	6800      	ldr	r0, [r0, #0]
    5428:	2804      	cmp	r0, #4
    542a:	d048      	beq.n	54be <get_int_value@@Base+0xf86>
    542c:	f001 ef88 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5430:	4958      	ldr	r1, [pc, #352]	@ (5594 <get_int_value@@Base+0x105c>)
    5432:	4602      	mov	r2, r0
    5434:	2003      	movs	r0, #3
    5436:	4479      	add	r1, pc
    5438:	f001 ee52 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    543c:	e03f      	b.n	54be <get_int_value@@Base+0xf86>
    543e:	4605      	mov	r5, r0
    5440:	200b      	movs	r0, #11
    5442:	f640 72ff 	movw	r2, #4095	@ 0xfff
    5446:	f44f 5380 	mov.w	r3, #4096	@ 0x1000
    544a:	9000      	str	r0, [sp, #0]
    544c:	4620      	mov	r0, r4
    544e:	4952      	ldr	r1, [pc, #328]	@ (5598 <get_int_value@@Base+0x1060>)
    5450:	4479      	add	r1, pc
    5452:	f001 ef86 	blx	7360 <__aeabi_memclr@@Base+0x3b8>
    5456:	2700      	movs	r7, #0
    5458:	f50d 5e80 	add.w	lr, sp, #4096	@ 0x1000
    545c:	4620      	mov	r0, r4
    545e:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    5462:	f88e 722f 	strb.w	r7, [lr, #559]	@ 0x22f
    5466:	f001 ef84 	blx	7370 <__aeabi_memclr@@Base+0x3c8>
    546a:	eb04 0800 	add.w	r8, r4, r0
    546e:	202f      	movs	r0, #47	@ 0x2f
    5470:	f808 0b01 	strb.w	r0, [r8], #1
    5474:	a80c      	add	r0, sp, #48	@ 0x30
    5476:	eb00 0a07 	add.w	sl, r0, r7
    547a:	f8da 000c 	ldr.w	r0, [sl, #12]
    547e:	b1b8      	cbz	r0, 54b0 <get_int_value@@Base+0xf78>
    5480:	4620      	mov	r0, r4
    5482:	f44f 5180 	mov.w	r1, #4096	@ 0x1000
    5486:	f001 ef74 	blx	7370 <__aeabi_memclr@@Base+0x3c8>
    548a:	f640 71ff 	movw	r1, #4095	@ 0xfff
    548e:	1a0a      	subs	r2, r1, r0
    5490:	f10a 0110 	add.w	r1, sl, #16
    5494:	4640      	mov	r0, r8
    5496:	f001 ef7c 	blx	7390 <__aeabi_memclr@@Base+0x3e8>
    549a:	f89a 0005 	ldrb.w	r0, [sl, #5]
    549e:	07c0      	lsls	r0, r0, #31
    54a0:	d103      	bne.n	54aa <get_int_value@@Base+0xf72>
    54a2:	4620      	mov	r0, r4
    54a4:	f7ff fe86 	bl	51b4 <get_int_value@@Base+0xc7c>
    54a8:	e002      	b.n	54b0 <get_int_value@@Base+0xf78>
    54aa:	4620      	mov	r0, r4
    54ac:	f000 f87c 	bl	55a8 <get_int_value@@Base+0x1070>
    54b0:	f8da 000c 	ldr.w	r0, [sl, #12]
    54b4:	3010      	adds	r0, #16
    54b6:	1a2d      	subs	r5, r5, r0
    54b8:	4407      	add	r7, r0
    54ba:	2d0f      	cmp	r5, #15
    54bc:	dcda      	bgt.n	5474 <get_int_value@@Base+0xf3c>
    54be:	f8dd a00c 	ldr.w	sl, [sp, #12]
    54c2:	9d07      	ldr	r5, [sp, #28]
    54c4:	46b0      	mov	r8, r6
    54c6:	6829      	ldr	r1, [r5, #0]
    54c8:	2902      	cmp	r1, #2
    54ca:	f6ff af88 	blt.w	53de <get_int_value@@Base+0xea6>
    54ce:	2701      	movs	r7, #1
    54d0:	4658      	mov	r0, fp
    54d2:	f8db 0000 	ldr.w	r0, [fp]
    54d6:	eb00 01c7 	add.w	r1, r0, r7, lsl #3
    54da:	88c9      	ldrh	r1, [r1, #6]
    54dc:	07c9      	lsls	r1, r1, #31
    54de:	d104      	bne.n	54ea <get_int_value@@Base+0xfb2>
    54e0:	6829      	ldr	r1, [r5, #0]
    54e2:	3701      	adds	r7, #1
    54e4:	428f      	cmp	r7, r1
    54e6:	dbf3      	blt.n	54d0 <get_int_value@@Base+0xf98>
    54e8:	e779      	b.n	53de <get_int_value@@Base+0xea6>
    54ea:	f850 0037 	ldr.w	r0, [r0, r7, lsl #3]
    54ee:	4641      	mov	r1, r8
    54f0:	2210      	movs	r2, #16
    54f2:	f001 edde 	blx	70b0 <__aeabi_memclr@@Base+0x108>
    54f6:	280f      	cmp	r0, #15
    54f8:	dc06      	bgt.n	5508 <get_int_value@@Base+0xfd0>
    54fa:	9904      	ldr	r1, [sp, #16]
    54fc:	2003      	movs	r0, #3
    54fe:	f001 edf0 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5502:	2002      	movs	r0, #2
    5504:	f7ff fcf8 	bl	4ef8 <get_int_value@@Base+0x9c0>
    5508:	f8bd 5028 	ldrh.w	r5, [sp, #40]	@ 0x28
    550c:	f8bd 602a 	ldrh.w	r6, [sp, #42]	@ 0x2a
    5510:	9c0b      	ldr	r4, [sp, #44]	@ 0x2c
    5512:	9906      	ldr	r1, [sp, #24]
    5514:	2003      	movs	r0, #3
    5516:	464a      	mov	r2, r9
    5518:	462b      	mov	r3, r5
    551a:	e9cd 6400 	strd	r6, r4, [sp]
    551e:	f001 ede0 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5522:	2d01      	cmp	r5, #1
    5524:	9d07      	ldr	r5, [sp, #28]
    5526:	d1db      	bne.n	54e0 <get_int_value@@Base+0xfa8>
    5528:	9905      	ldr	r1, [sp, #20]
    552a:	4650      	mov	r0, sl
    552c:	2901      	cmp	r1, #1
    552e:	dbd7      	blt.n	54e0 <get_int_value@@Base+0xfa8>
    5530:	6802      	ldr	r2, [r0, #0]
    5532:	42b2      	cmp	r2, r6
    5534:	d003      	beq.n	553e <get_int_value@@Base+0x1006>
    5536:	3004      	adds	r0, #4
    5538:	3901      	subs	r1, #1
    553a:	d1f9      	bne.n	5530 <get_int_value@@Base+0xff8>
    553c:	e7d0      	b.n	54e0 <get_int_value@@Base+0xfa8>
    553e:	4817      	ldr	r0, [pc, #92]	@ (559c <get_int_value@@Base+0x1064>)
    5540:	2c01      	cmp	r4, #1
    5542:	4478      	add	r0, pc
    5544:	d106      	bne.n	5554 <get_int_value@@Base+0x101c>
    5546:	2101      	movs	r1, #1
    5548:	7001      	strb	r1, [r0, #0]
    554a:	4815      	ldr	r0, [pc, #84]	@ (55a0 <get_int_value@@Base+0x1068>)
    554c:	4478      	add	r0, pc
    554e:	f001 ef38 	blx	73c0 <__aeabi_memclr@@Base+0x418>
    5552:	e7c5      	b.n	54e0 <get_int_value@@Base+0xfa8>
    5554:	2100      	movs	r1, #0
    5556:	7001      	strb	r1, [r0, #0]
    5558:	e7c2      	b.n	54e0 <get_int_value@@Base+0xfa8>
    555a:	bf00      	nop
    555c:	4b64      	ldr	r3, [pc, #400]	@ (56f0 <get_int_value@@Base+0x11b8>)
    555e:	0000      	movs	r0, r0
    5560:	4b62      	ldr	r3, [pc, #392]	@ (56ec <get_int_value@@Base+0x11b4>)
    5562:	0000      	movs	r0, r0
    5564:	d980      	bls.n	5468 <get_int_value@@Base+0xf30>
    5566:	ffff 4b44 	vtbx.8	d20, {d15-d18}, d4
    556a:	0000      	movs	r0, r0
    556c:	d739      	bvc.n	55e2 <get_int_value@@Base+0x10aa>
    556e:	ffff d95a 	vqrshrn.u64	d29, q5, #1
    5572:	ffff d940 	vtbx.8	d29, {d15-d16}, d0
    5576:	ffff d91a 	vqshrn.u64	d29, q5, #1
    557a:	ffff d3f7 	vrsra.u64	<illegal reg q14.5>, <illegal reg q11.5>, #1
    557e:	ffff d691 	vqshlu.s64	d29, d1, #63	@ 0x3f
    5582:	ffff d886 	vtbl.8	d29, {d31}, d6
    5586:	ffff db63 	vtbx.8	d29, {d15-d18}, d19
    558a:	ffff db7e 			@ <UNDEFINED> instruction: 0xffffdb7e
    558e:	ffff d929 	vtbl.8	d29, {d15-d16}, d25
    5592:	ffff df62 	vqrdmlsh.s<illegal width 64>	<illegal reg q14.5>, <illegal reg q7.5>, d18[0]
    5596:	ffff d7f0 	vqshl.u64	<illegal reg q14.5>, q8, #63	@ 0x3f
    559a:	ffff 48d2 			@ <UNDEFINED> instruction: 0xffff48d2
    559e:	0000      	movs	r0, r0
    55a0:	48b0      	ldr	r0, [pc, #704]	@ (5864 <get_int_value@@Base+0x132c>)
    55a2:	0000      	movs	r0, r0
    55a4:	d58b      	bpl.n	54be <get_int_value@@Base+0xf86>
    55a6:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    55aa:	4ff0      	ldr	r7, [pc, #960]	@ (596c <get_int_value@@Base+0x1434>)
    55ac:	b0c1      	sub	sp, #260	@ 0x104
    55ae:	4681      	mov	r9, r0
    55b0:	4865      	ldr	r0, [pc, #404]	@ (5748 <get_int_value@@Base+0x1210>)
    55b2:	2400      	movs	r4, #0
    55b4:	2150      	movs	r1, #80	@ 0x50
    55b6:	4478      	add	r0, pc
    55b8:	f8d0 a000 	ldr.w	sl, [r0]
    55bc:	f8da 0000 	ldr.w	r0, [sl]
    55c0:	9040      	str	r0, [sp, #256]	@ 0x100
    55c2:	9403      	str	r4, [sp, #12]
    55c4:	a82c      	add	r0, sp, #176	@ 0xb0
    55c6:	f001 ecf0 	blx	6fa8 <__aeabi_memclr@@Base>
    55ca:	a818      	add	r0, sp, #96	@ 0x60
    55cc:	2150      	movs	r1, #80	@ 0x50
    55ce:	f001 ecec 	blx	6fa8 <__aeabi_memclr@@Base>
    55d2:	a804      	add	r0, sp, #16
    55d4:	2150      	movs	r1, #80	@ 0x50
    55d6:	f001 ece8 	blx	6fa8 <__aeabi_memclr@@Base>
    55da:	4648      	mov	r0, r9
    55dc:	2102      	movs	r1, #2
    55de:	e9cd 4400 	strd	r4, r4, [sp]
    55e2:	f001 ed5e 	blx	70a0 <__aeabi_memclr@@Base+0xf8>
    55e6:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    55ea:	dd11      	ble.n	5610 <get_int_value@@Base+0x10d8>
    55ec:	f244 5101 	movw	r1, #17665	@ 0x4501
    55f0:	aa03      	add	r2, sp, #12
    55f2:	4683      	mov	fp, r0
    55f4:	f2c8 0104 	movt	r1, #32772	@ 0x8004
    55f8:	f001 eeea 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    55fc:	b188      	cbz	r0, 5622 <get_int_value@@Base+0x10ea>
    55fe:	f001 ee98 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5602:	6800      	ldr	r0, [r0, #0]
    5604:	f001 ee9c 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5608:	4951      	ldr	r1, [pc, #324]	@ (5750 <get_int_value@@Base+0x1218>)
    560a:	4603      	mov	r3, r0
    560c:	4479      	add	r1, pc
    560e:	e019      	b.n	5644 <get_int_value@@Base+0x110c>
    5610:	f001 ee8e 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5614:	6800      	ldr	r0, [r0, #0]
    5616:	f001 ee94 	blx	7340 <__aeabi_memclr@@Base+0x398>
    561a:	494c      	ldr	r1, [pc, #304]	@ (574c <get_int_value@@Base+0x1214>)
    561c:	4603      	mov	r3, r0
    561e:	4479      	add	r1, pc
    5620:	e010      	b.n	5644 <get_int_value@@Base+0x110c>
    5622:	f244 5102 	movw	r1, #17666	@ 0x4502
    5626:	466a      	mov	r2, sp
    5628:	4658      	mov	r0, fp
    562a:	f2c8 0108 	movt	r1, #32776	@ 0x8008
    562e:	f001 eed0 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    5632:	b198      	cbz	r0, 565c <get_int_value@@Base+0x1124>
    5634:	f001 ee7c 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5638:	6800      	ldr	r0, [r0, #0]
    563a:	f001 ee82 	blx	7340 <__aeabi_memclr@@Base+0x398>
    563e:	4945      	ldr	r1, [pc, #276]	@ (5754 <get_int_value@@Base+0x121c>)
    5640:	4603      	mov	r3, r0
    5642:	4479      	add	r1, pc
    5644:	2003      	movs	r0, #3
    5646:	464a      	mov	r2, r9
    5648:	f001 ed4a 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    564c:	f8da 0000 	ldr.w	r0, [sl]
    5650:	9940      	ldr	r1, [sp, #256]	@ 0x100
    5652:	1a40      	subs	r0, r0, r1
    5654:	d175      	bne.n	5742 <get_int_value@@Base+0x120a>
    5656:	b041      	add	sp, #260	@ 0x104
    5658:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    565c:	2400      	movs	r4, #0
    565e:	f244 5106 	movw	r1, #17670	@ 0x4506
    5662:	4658      	mov	r0, fp
    5664:	f88d 40af 	strb.w	r4, [sp, #175]	@ 0xaf
    5668:	f88d 40ff 	strb.w	r4, [sp, #255]	@ 0xff
    566c:	f88d 405f 	strb.w	r4, [sp, #95]	@ 0x5f
    5670:	f2c8 014f 	movt	r1, #32847	@ 0x804f
    5674:	aa2c      	add	r2, sp, #176	@ 0xb0
    5676:	f001 eeac 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    567a:	2800      	cmp	r0, #0
    567c:	dc01      	bgt.n	5682 <get_int_value@@Base+0x114a>
    567e:	f88d 40b0 	strb.w	r4, [sp, #176]	@ 0xb0
    5682:	4835      	ldr	r0, [pc, #212]	@ (5758 <get_int_value@@Base+0x1220>)
    5684:	4f35      	ldr	r7, [pc, #212]	@ (575c <get_int_value@@Base+0x1224>)
    5686:	2500      	movs	r5, #0
    5688:	ae2c      	add	r6, sp, #176	@ 0xb0
    568a:	4478      	add	r0, pc
    568c:	447f      	add	r7, pc
    568e:	4680      	mov	r8, r0
    5690:	f858 4025 	ldr.w	r4, [r8, r5, lsl #2]
    5694:	2003      	movs	r0, #3
    5696:	4639      	mov	r1, r7
    5698:	4632      	mov	r2, r6
    569a:	4623      	mov	r3, r4
    569c:	f001 ed20 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    56a0:	4630      	mov	r0, r6
    56a2:	4621      	mov	r1, r4
    56a4:	f001 ee9c 	blx	73e0 <__aeabi_memclr@@Base+0x438>
    56a8:	b918      	cbnz	r0, 56b2 <get_int_value@@Base+0x117a>
    56aa:	3501      	adds	r5, #1
    56ac:	2d03      	cmp	r5, #3
    56ae:	d1ef      	bne.n	5690 <get_int_value@@Base+0x1158>
    56b0:	e7cc      	b.n	564c <get_int_value@@Base+0x1114>
    56b2:	f244 5406 	movw	r4, #17670	@ 0x4506
    56b6:	aa18      	add	r2, sp, #96	@ 0x60
    56b8:	4658      	mov	r0, fp
    56ba:	f2c8 044f 	movt	r4, #32847	@ 0x804f
    56be:	1c61      	adds	r1, r4, #1
    56c0:	f001 ee86 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    56c4:	2800      	cmp	r0, #0
    56c6:	dc02      	bgt.n	56ce <get_int_value@@Base+0x1196>
    56c8:	2000      	movs	r0, #0
    56ca:	f88d 0060 	strb.w	r0, [sp, #96]	@ 0x60
    56ce:	1ca1      	adds	r1, r4, #2
    56d0:	aa04      	add	r2, sp, #16
    56d2:	4658      	mov	r0, fp
    56d4:	f001 ee7c 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    56d8:	2800      	cmp	r0, #0
    56da:	dc02      	bgt.n	56e2 <get_int_value@@Base+0x11aa>
    56dc:	2000      	movs	r0, #0
    56de:	f88d 0010 	strb.w	r0, [sp, #16]
    56e2:	4c1f      	ldr	r4, [pc, #124]	@ (5760 <get_int_value@@Base+0x1228>)
    56e4:	2108      	movs	r1, #8
    56e6:	447c      	add	r4, pc
    56e8:	6820      	ldr	r0, [r4, #0]
    56ea:	4d1e      	ldr	r5, [pc, #120]	@ (5764 <get_int_value@@Base+0x122c>)
    56ec:	447d      	add	r5, pc
    56ee:	eb01 01c0 	add.w	r1, r1, r0, lsl #3
    56f2:	6828      	ldr	r0, [r5, #0]
    56f4:	f001 ee7c 	blx	73f0 <__aeabi_memclr@@Base+0x448>
    56f8:	b1e8      	cbz	r0, 5736 <get_int_value@@Base+0x11fe>
    56fa:	6028      	str	r0, [r5, #0]
    56fc:	6820      	ldr	r0, [r4, #0]
    56fe:	2104      	movs	r1, #4
    5700:	4e1a      	ldr	r6, [pc, #104]	@ (576c <get_int_value@@Base+0x1234>)
    5702:	eb01 0180 	add.w	r1, r1, r0, lsl #2
    5706:	447e      	add	r6, pc
    5708:	6830      	ldr	r0, [r6, #0]
    570a:	f001 ee72 	blx	73f0 <__aeabi_memclr@@Base+0x448>
    570e:	b190      	cbz	r0, 5736 <get_int_value@@Base+0x11fe>
    5710:	6030      	str	r0, [r6, #0]
    5712:	6828      	ldr	r0, [r5, #0]
    5714:	6821      	ldr	r1, [r4, #0]
    5716:	f840 b031 	str.w	fp, [r0, r1, lsl #3]
    571a:	eb00 00c1 	add.w	r0, r0, r1, lsl #3
    571e:	2101      	movs	r1, #1
    5720:	8081      	strh	r1, [r0, #4]
    5722:	4648      	mov	r0, r9
    5724:	f001 ee6c 	blx	7400 <__aeabi_memclr@@Base+0x458>
    5728:	6831      	ldr	r1, [r6, #0]
    572a:	6822      	ldr	r2, [r4, #0]
    572c:	f841 0022 	str.w	r0, [r1, r2, lsl #2]
    5730:	1c50      	adds	r0, r2, #1
    5732:	6020      	str	r0, [r4, #0]
    5734:	e78a      	b.n	564c <get_int_value@@Base+0x1114>
    5736:	490c      	ldr	r1, [pc, #48]	@ (5768 <get_int_value@@Base+0x1230>)
    5738:	2003      	movs	r0, #3
    573a:	4479      	add	r1, pc
    573c:	f001 ecd0 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5740:	e784      	b.n	564c <get_int_value@@Base+0x1114>
    5742:	f001 eca6 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    5746:	bf00      	nop
    5748:	35ba      	adds	r5, #186	@ 0xba
    574a:	0000      	movs	r0, r0
    574c:	daef      	bge.n	572e <get_int_value@@Base+0x11f6>
    574e:	ffff dd57 	vcvt.u16.f16	<illegal reg q14.5>, <illegal reg q3.5>, #1
    5752:	ffff d641 	vmlsl.u<illegal width 64>	<illegal reg q14.5>, d15, d1[0]
    5756:	ffff 3116 	vsra.u32	d19, d6, #1
    575a:	0000      	movs	r0, r0
    575c:	d543      	bpl.n	57e6 <get_int_value@@Base+0x12ae>
    575e:	ffff 471e 	vqshl.u32	d20, d14, #31
    5762:	0000      	movs	r0, r0
    5764:	4720      	bx	r4
    5766:	0000      	movs	r0, r0
    5768:	dbd7      	blt.n	571a <get_int_value@@Base+0x11e2>
    576a:	ffff 4702 	vabdl.u<illegal width 64>	q10, d15, d2
    576e:	0000      	movs	r0, r0
    5770:	b570      	push	{r4, r5, r6, lr}
    5772:	b082      	sub	sp, #8
    5774:	4813      	ldr	r0, [pc, #76]	@ (57c4 <get_int_value@@Base+0x128c>)
    5776:	466d      	mov	r5, sp
    5778:	4478      	add	r0, pc
    577a:	6806      	ldr	r6, [r0, #0]
    577c:	6830      	ldr	r0, [r6, #0]
    577e:	9001      	str	r0, [sp, #4]
    5780:	4628      	mov	r0, r5
    5782:	f000 fc2b 	bl	5fdc <get_int_value@@Base+0x1aa4>
    5786:	4c10      	ldr	r4, [pc, #64]	@ (57c8 <get_int_value@@Base+0x1290>)
    5788:	4629      	mov	r1, r5
    578a:	447c      	add	r4, pc
    578c:	4620      	mov	r0, r4
    578e:	f7ff f839 	bl	4804 <get_int_value@@Base+0x2cc>
    5792:	9800      	ldr	r0, [sp, #0]
    5794:	b130      	cbz	r0, 57a4 <get_int_value@@Base+0x126c>
    5796:	6801      	ldr	r1, [r0, #0]
    5798:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    579c:	4408      	add	r0, r1
    579e:	4669      	mov	r1, sp
    57a0:	f001 ecae 	blx	7100 <__aeabi_memclr@@Base+0x158>
    57a4:	6820      	ldr	r0, [r4, #0]
    57a6:	b920      	cbnz	r0, 57b2 <get_int_value@@Base+0x127a>
    57a8:	4908      	ldr	r1, [pc, #32]	@ (57cc <get_int_value@@Base+0x1294>)
    57aa:	2003      	movs	r0, #3
    57ac:	4479      	add	r1, pc
    57ae:	f001 ec98 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    57b2:	6830      	ldr	r0, [r6, #0]
    57b4:	9901      	ldr	r1, [sp, #4]
    57b6:	1a40      	subs	r0, r0, r1
    57b8:	d101      	bne.n	57be <get_int_value@@Base+0x1286>
    57ba:	b002      	add	sp, #8
    57bc:	bd70      	pop	{r4, r5, r6, pc}
    57be:	f001 ec68 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    57c2:	bf00      	nop
    57c4:	33f8      	adds	r3, #248	@ 0xf8
    57c6:	0000      	movs	r0, r0
    57c8:	469a      	mov	sl, r3
    57ca:	0000      	movs	r0, r0
    57cc:	cf43      	ldmia	r7!, {r0, r1, r6}
    57ce:	ffff b5f0 	vsli.64	<illegal reg q13.5>, q8, #63	@ 0x3f
    57d2:	b087      	sub	sp, #28
    57d4:	482a      	ldr	r0, [pc, #168]	@ (5880 <get_int_value@@Base+0x1348>)
    57d6:	4478      	add	r0, pc
    57d8:	6807      	ldr	r7, [r0, #0]
    57da:	6838      	ldr	r0, [r7, #0]
    57dc:	9006      	str	r0, [sp, #24]
    57de:	4829      	ldr	r0, [pc, #164]	@ (5884 <get_int_value@@Base+0x134c>)
    57e0:	4478      	add	r0, pc
    57e2:	f7fe fea9 	bl	4538 <get_int_value@@Base>
    57e6:	4606      	mov	r6, r0
    57e8:	4827      	ldr	r0, [pc, #156]	@ (5888 <get_int_value@@Base+0x1350>)
    57ea:	4478      	add	r0, pc
    57ec:	f7fe fea4 	bl	4538 <get_int_value@@Base>
    57f0:	4605      	mov	r5, r0
    57f2:	4826      	ldr	r0, [pc, #152]	@ (588c <get_int_value@@Base+0x1354>)
    57f4:	4478      	add	r0, pc
    57f6:	f7fe fe9f 	bl	4538 <get_int_value@@Base>
    57fa:	4925      	ldr	r1, [pc, #148]	@ (5890 <get_int_value@@Base+0x1358>)
    57fc:	4604      	mov	r4, r0
    57fe:	2003      	movs	r0, #3
    5800:	4632      	mov	r2, r6
    5802:	462b      	mov	r3, r5
    5804:	4479      	add	r1, pc
    5806:	f001 ec6c 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    580a:	2e09      	cmp	r6, #9
    580c:	bf08      	it	eq
    580e:	2d00      	cmpeq	r5, #0
    5810:	d003      	beq.n	581a <get_int_value@@Base+0x12e2>
    5812:	4820      	ldr	r0, [pc, #128]	@ (5894 <get_int_value@@Base+0x135c>)
    5814:	4478      	add	r0, pc
    5816:	6800      	ldr	r0, [r0, #0]
    5818:	e003      	b.n	5822 <get_int_value@@Base+0x12ea>
    581a:	491f      	ldr	r1, [pc, #124]	@ (5898 <get_int_value@@Base+0x1360>)
    581c:	2014      	movs	r0, #20
    581e:	4479      	add	r1, pc
    5820:	6008      	str	r0, [r1, #0]
    5822:	2100      	movs	r1, #0
    5824:	f248 0281 	movw	r2, #32897	@ 0x8081
    5828:	e9cd 1102 	strd	r1, r1, [sp, #8]
    582c:	f8cd 1011 	str.w	r1, [sp, #17]
    5830:	f8cd 100d 	str.w	r1, [sp, #13]
    5834:	f2c8 0280 	movt	r2, #32896	@ 0x8080
    5838:	4918      	ldr	r1, [pc, #96]	@ (589c <get_int_value@@Base+0x1364>)
    583a:	4479      	add	r1, pc
    583c:	6809      	ldr	r1, [r1, #0]
    583e:	3108      	adds	r1, #8
    5840:	9100      	str	r1, [sp, #0]
    5842:	2c00      	cmp	r4, #0
    5844:	bf08      	it	eq
    5846:	f240 74ff 	movweq	r4, #2047	@ 0x7ff
    584a:	fb00 f104 	mul.w	r1, r0, r4
    584e:	ea40 4000 	orr.w	r0, r0, r0, lsl #16
    5852:	fb52 1101 	smmla	r1, r2, r1, r1
    5856:	09ca      	lsrs	r2, r1, #7
    5858:	eb02 71d1 	add.w	r1, r2, r1, lsr #31
    585c:	ea40 2001 	orr.w	r0, r0, r1, lsl #8
    5860:	4669      	mov	r1, sp
    5862:	f040 407f 	orr.w	r0, r0, #4278190080	@ 0xff000000
    5866:	9001      	str	r0, [sp, #4]
    5868:	2000      	movs	r0, #0
    586a:	f7fe ffe3 	bl	4834 <get_int_value@@Base+0x2fc>
    586e:	6838      	ldr	r0, [r7, #0]
    5870:	9906      	ldr	r1, [sp, #24]
    5872:	1a40      	subs	r0, r0, r1
    5874:	d101      	bne.n	587a <get_int_value@@Base+0x1342>
    5876:	b007      	add	sp, #28
    5878:	bdf0      	pop	{r4, r5, r6, r7, pc}
    587a:	f001 ec0a 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    587e:	bf00      	nop
    5880:	339a      	adds	r3, #154	@ 0x9a
    5882:	0000      	movs	r0, r0
    5884:	d345      	bcc.n	5912 <get_int_value@@Base+0x13da>
    5886:	ffff d0c2 	vmla.i<illegal width 64>	<illegal reg q14.5>, <illegal reg q15.5>, d2[0]
    588a:	ffff d355 	vrsra.u32	<illegal reg q14.5>, <illegal reg q2.5>, #1
    588e:	ffff d83d 	vqshrun.s64	d29, <illegal reg q14.5>, #1
    5892:	ffff 4574 	vsli.32	q10, q10, #31
    5896:	0000      	movs	r0, r0
    5898:	456a      	cmp	r2, sp
    589a:	0000      	movs	r0, r0
    589c:	333e      	adds	r3, #62	@ 0x3e
    589e:	0000      	movs	r0, r0
    58a0:	b510      	push	{r4, lr}
    58a2:	b088      	sub	sp, #32
    58a4:	a901      	add	r1, sp, #4
    58a6:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    58aa:	1d08      	adds	r0, r1, #4
    58ac:	f940 0a8f 	vst1.32	{d16-d17}, [r0]
    58b0:	2000      	movs	r0, #0
    58b2:	f88d 0018 	strb.w	r0, [sp, #24]
    58b6:	480a      	ldr	r0, [pc, #40]	@ (58e0 <get_int_value@@Base+0x13a8>)
    58b8:	4478      	add	r0, pc
    58ba:	6800      	ldr	r0, [r0, #0]
    58bc:	3008      	adds	r0, #8
    58be:	9001      	str	r0, [sp, #4]
    58c0:	4808      	ldr	r0, [pc, #32]	@ (58e4 <get_int_value@@Base+0x13ac>)
    58c2:	4478      	add	r0, pc
    58c4:	6804      	ldr	r4, [r0, #0]
    58c6:	6820      	ldr	r0, [r4, #0]
    58c8:	9007      	str	r0, [sp, #28]
    58ca:	2000      	movs	r0, #0
    58cc:	f7fe ffb2 	bl	4834 <get_int_value@@Base+0x2fc>
    58d0:	6820      	ldr	r0, [r4, #0]
    58d2:	9907      	ldr	r1, [sp, #28]
    58d4:	1a40      	subs	r0, r0, r1
    58d6:	d101      	bne.n	58dc <get_int_value@@Base+0x13a4>
    58d8:	b008      	add	sp, #32
    58da:	bd10      	pop	{r4, pc}
    58dc:	f001 ebd8 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    58e0:	32c0      	adds	r2, #192	@ 0xc0
    58e2:	0000      	movs	r0, r0
    58e4:	32ae      	adds	r2, #174	@ 0xae
    58e6:	0000      	movs	r0, r0
    58e8:	b5f0      	push	{r4, r5, r6, r7, lr}
    58ea:	b083      	sub	sp, #12
    58ec:	481a      	ldr	r0, [pc, #104]	@ (5958 <get_int_value@@Base+0x1420>)
    58ee:	4478      	add	r0, pc
    58f0:	f7fe fe22 	bl	4538 <get_int_value@@Base>
    58f4:	4604      	mov	r4, r0
    58f6:	4819      	ldr	r0, [pc, #100]	@ (595c <get_int_value@@Base+0x1424>)
    58f8:	4478      	add	r0, pc
    58fa:	f7fe fe1d 	bl	4538 <get_int_value@@Base>
    58fe:	4605      	mov	r5, r0
    5900:	4817      	ldr	r0, [pc, #92]	@ (5960 <get_int_value@@Base+0x1428>)
    5902:	4478      	add	r0, pc
    5904:	f7fe fe18 	bl	4538 <get_int_value@@Base>
    5908:	4606      	mov	r6, r0
    590a:	4816      	ldr	r0, [pc, #88]	@ (5964 <get_int_value@@Base+0x142c>)
    590c:	4478      	add	r0, pc
    590e:	f7fe fe13 	bl	4538 <get_int_value@@Base>
    5912:	e9cd 5600 	strd	r5, r6, [sp]
    5916:	4607      	mov	r7, r0
    5918:	2003      	movs	r0, #3
    591a:	4623      	mov	r3, r4
    591c:	4912      	ldr	r1, [pc, #72]	@ (5968 <get_int_value@@Base+0x1430>)
    591e:	4a13      	ldr	r2, [pc, #76]	@ (596c <get_int_value@@Base+0x1434>)
    5920:	4479      	add	r1, pc
    5922:	447a      	add	r2, pc
    5924:	f001 ebdc 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5928:	f640 10c3 	movw	r0, #2499	@ 0x9c3
    592c:	2100      	movs	r1, #0
    592e:	4287      	cmp	r7, r0
    5930:	bf88      	it	hi
    5932:	2101      	movhi	r1, #1
    5934:	1e60      	subs	r0, r4, #1
    5936:	1e6a      	subs	r2, r5, #1
    5938:	fab0 f080 	clz	r0, r0
    593c:	fab2 f282 	clz	r2, r2
    5940:	0940      	lsrs	r0, r0, #5
    5942:	0952      	lsrs	r2, r2, #5
    5944:	4310      	orrs	r0, r2
    5946:	1e72      	subs	r2, r6, #1
    5948:	fab2 f282 	clz	r2, r2
    594c:	0952      	lsrs	r2, r2, #5
    594e:	4310      	orrs	r0, r2
    5950:	4308      	orrs	r0, r1
    5952:	b003      	add	sp, #12
    5954:	bdf0      	pop	{r4, r5, r6, r7, pc}
    5956:	bf00      	nop
    5958:	d730      	bvc.n	59bc <get_int_value@@Base+0x1484>
    595a:	ffff cfb4 			@ <UNDEFINED> instruction: 0xffffcfb4
    595e:	ffff d08e 	vaddl.u<illegal width 64>	<illegal reg q14.5>, d31, d14
    5962:	ffff d66b 	vmlsl.u<illegal width 64>	<illegal reg q14.5>, d15, d27[0]
    5966:	ffff cf08 			@ <UNDEFINED> instruction: 0xffffcf08
    596a:	ffff d1e6 			@ <UNDEFINED> instruction: 0xffffd1e6
    596e:	ffff b580 	vabal.u<illegal width 64>	<illegal reg q13.5>, d31, d0
    5972:	480a      	ldr	r0, [pc, #40]	@ (599c <get_int_value@@Base+0x1464>)
    5974:	4478      	add	r0, pc
    5976:	7800      	ldrb	r0, [r0, #0]
    5978:	b100      	cbz	r0, 597c <get_int_value@@Base+0x1444>
    597a:	bd80      	pop	{r7, pc}
    597c:	f7ff ffb4 	bl	58e8 <get_int_value@@Base+0x13b0>
    5980:	b128      	cbz	r0, 598e <get_int_value@@Base+0x1456>
    5982:	4807      	ldr	r0, [pc, #28]	@ (59a0 <get_int_value@@Base+0x1468>)
    5984:	4478      	add	r0, pc
    5986:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    598a:	f001 bb43 	b.w	7014 <__aeabi_memclr@@Base+0x6c>
    598e:	4905      	ldr	r1, [pc, #20]	@ (59a4 <get_int_value@@Base+0x146c>)
    5990:	2003      	movs	r0, #3
    5992:	4479      	add	r1, pc
    5994:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    5998:	f001 bb0c 	b.w	6fb4 <__aeabi_memclr@@Base+0xc>
    599c:	44b4      	add	ip, r6
    599e:	0000      	movs	r0, r0
    59a0:	449c      	add	ip, r3
    59a2:	0000      	movs	r0, r0
    59a4:	d86e      	bhi.n	5a84 <get_int_value@@Base+0x154c>
    59a6:	ffff b580 	vabal.u<illegal width 64>	<illegal reg q13.5>, d31, d0
    59aa:	b082      	sub	sp, #8
    59ac:	4907      	ldr	r1, [pc, #28]	@ (59cc <get_int_value@@Base+0x1494>)
    59ae:	4479      	add	r1, pc
    59b0:	780b      	ldrb	r3, [r1, #0]
    59b2:	9000      	str	r0, [sp, #0]
    59b4:	2003      	movs	r0, #3
    59b6:	4906      	ldr	r1, [pc, #24]	@ (59d0 <get_int_value@@Base+0x1498>)
    59b8:	4a06      	ldr	r2, [pc, #24]	@ (59d4 <get_int_value@@Base+0x149c>)
    59ba:	4479      	add	r1, pc
    59bc:	447a      	add	r2, pc
    59be:	f001 eb90 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    59c2:	b002      	add	sp, #8
    59c4:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    59c8:	f7ff bfd2 	b.w	5970 <get_int_value@@Base+0x1438>
    59cc:	447a      	add	r2, pc
    59ce:	0000      	movs	r0, r0
    59d0:	da85      	bge.n	58de <get_int_value@@Base+0x13a6>
    59d2:	ffff d2f7 	vrshr.u64	<illegal reg q14.5>, <illegal reg q11.5>, #1
    59d6:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    59da:	47f0      	blx	lr
    59dc:	b084      	sub	sp, #16
    59de:	4680      	mov	r8, r0
    59e0:	4826      	ldr	r0, [pc, #152]	@ (5a7c <get_int_value@@Base+0x1544>)
    59e2:	4478      	add	r0, pc
    59e4:	f7fe fda8 	bl	4538 <get_int_value@@Base>
    59e8:	f644 59d3 	movw	r9, #19923	@ 0x4dd3
    59ec:	4607      	mov	r7, r0
    59ee:	f2c1 0962 	movt	r9, #4194	@ 0x1062
    59f2:	fb50 f009 	smmul	r0, r0, r9
    59f6:	1181      	asrs	r1, r0, #6
    59f8:	eb01 75d0 	add.w	r5, r1, r0, lsr #31
    59fc:	4820      	ldr	r0, [pc, #128]	@ (5a80 <get_int_value@@Base+0x1548>)
    59fe:	4478      	add	r0, pc
    5a00:	f7fe fd9a 	bl	4538 <get_int_value@@Base>
    5a04:	fb50 f009 	smmul	r0, r0, r9
    5a08:	1181      	asrs	r1, r0, #6
    5a0a:	eb01 7ad0 	add.w	sl, r1, r0, lsr #31
    5a0e:	481d      	ldr	r0, [pc, #116]	@ (5a84 <get_int_value@@Base+0x154c>)
    5a10:	4478      	add	r0, pc
    5a12:	f7fe fd91 	bl	4538 <get_int_value@@Base>
    5a16:	4604      	mov	r4, r0
    5a18:	481b      	ldr	r0, [pc, #108]	@ (5a88 <get_int_value@@Base+0x1550>)
    5a1a:	4478      	add	r0, pc
    5a1c:	f7fe fd8c 	bl	4538 <get_int_value@@Base>
    5a20:	4606      	mov	r6, r0
    5a22:	f64a 0078 	movw	r0, #43128	@ 0xa878
    5a26:	f2c0 0034 	movt	r0, #52	@ 0x34
    5a2a:	4287      	cmp	r7, r0
    5a2c:	462f      	mov	r7, r5
    5a2e:	db07      	blt.n	5a40 <get_int_value@@Base+0x1508>
    5a30:	fb0a f004 	mul.w	r0, sl, r4
    5a34:	fb50 f009 	smmul	r0, r0, r9
    5a38:	1181      	asrs	r1, r0, #6
    5a3a:	eb01 70d0 	add.w	r0, r1, r0, lsr #31
    5a3e:	1947      	adds	r7, r0, r5
    5a40:	e9cd 7a00 	strd	r7, sl, [sp]
    5a44:	9402      	str	r4, [sp, #8]
    5a46:	2003      	movs	r0, #3
    5a48:	4632      	mov	r2, r6
    5a4a:	462b      	mov	r3, r5
    5a4c:	490f      	ldr	r1, [pc, #60]	@ (5a8c <get_int_value@@Base+0x1554>)
    5a4e:	4479      	add	r1, pc
    5a50:	f001 eb46 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5a54:	2000      	movs	r0, #0
    5a56:	2100      	movs	r1, #0
    5a58:	f640 5248 	movw	r2, #3400	@ 0xd48
    5a5c:	4547      	cmp	r7, r8
    5a5e:	bfc8      	it	gt
    5a60:	2101      	movgt	r1, #1
    5a62:	4297      	cmp	r7, r2
    5a64:	f04f 0200 	mov.w	r2, #0
    5a68:	bfc8      	it	gt
    5a6a:	2201      	movgt	r2, #1
    5a6c:	2e05      	cmp	r6, #5
    5a6e:	bfc8      	it	gt
    5a70:	2001      	movgt	r0, #1
    5a72:	4010      	ands	r0, r2
    5a74:	4308      	orrs	r0, r1
    5a76:	b004      	add	sp, #16
    5a78:	e8bd 87f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, pc}
    5a7c:	d851      	bhi.n	5b22 <get_int_value@@Base+0x15ea>
    5a7e:	ffff d06f 	vmla.i<illegal width 64>	<illegal reg q14.5>, <illegal reg q7.5>, d31[0]
    5a82:	ffff d39b 	vrsra.u64	d29, d11, #1
    5a86:	ffff d766 			@ <UNDEFINED> instruction: 0xffffd766
    5a8a:	ffff ccd0 			@ <UNDEFINED> instruction: 0xffffccd0
    5a8e:	ffff b570 	vsli.32	<illegal reg q13.5>, q8, #31
    5a92:	b096      	sub	sp, #88	@ 0x58
    5a94:	4839      	ldr	r0, [pc, #228]	@ (5b7c <get_int_value@@Base+0x1644>)
    5a96:	efc0 0050 	vmov.i32	q8, #0	@ 0x00000000
    5a9a:	2600      	movs	r6, #0
    5a9c:	4478      	add	r0, pc
    5a9e:	6805      	ldr	r5, [r0, #0]
    5aa0:	6828      	ldr	r0, [r5, #0]
    5aa2:	9015      	str	r0, [sp, #84]	@ 0x54
    5aa4:	a90e      	add	r1, sp, #56	@ 0x38
    5aa6:	2014      	movs	r0, #20
    5aa8:	9612      	str	r6, [sp, #72]	@ 0x48
    5aaa:	f941 0ac0 	vst1.64	{d16-d17}, [r1], r0
    5aae:	600e      	str	r6, [r1, #0]
    5ab0:	a908      	add	r1, sp, #32
    5ab2:	960c      	str	r6, [sp, #48]	@ 0x30
    5ab4:	f941 0ac0 	vst1.64	{d16-d17}, [r1], r0
    5ab8:	600e      	str	r6, [r1, #0]
    5aba:	a902      	add	r1, sp, #8
    5abc:	9606      	str	r6, [sp, #24]
    5abe:	e9cd 6600 	strd	r6, r6, [sp]
    5ac2:	f941 0ac0 	vst1.64	{d16-d17}, [r1], r0
    5ac6:	600e      	str	r6, [r1, #0]
    5ac8:	f7ff ff0e 	bl	58e8 <get_int_value@@Base+0x13b0>
    5acc:	b968      	cbnz	r0, 5aea <get_int_value@@Base+0x15b2>
    5ace:	4c2c      	ldr	r4, [pc, #176]	@ (5b80 <get_int_value@@Base+0x1648>)
    5ad0:	447c      	add	r4, pc
    5ad2:	4620      	mov	r0, r4
    5ad4:	f001 eb4c 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    5ad8:	482a      	ldr	r0, [pc, #168]	@ (5b84 <get_int_value@@Base+0x164c>)
    5ada:	2103      	movs	r1, #3
    5adc:	4478      	add	r0, pc
    5ade:	6001      	str	r1, [r0, #0]
    5ae0:	4620      	mov	r0, r4
    5ae2:	f001 eb4e 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    5ae6:	f7ff f8af 	bl	4c48 <get_int_value@@Base+0x710>
    5aea:	4827      	ldr	r0, [pc, #156]	@ (5b88 <get_int_value@@Base+0x1650>)
    5aec:	2100      	movs	r1, #0
    5aee:	4478      	add	r0, pc
    5af0:	f001 eb9e 	blx	7230 <__aeabi_memclr@@Base+0x288>
    5af4:	4825      	ldr	r0, [pc, #148]	@ (5b8c <get_int_value@@Base+0x1654>)
    5af6:	2100      	movs	r1, #0
    5af8:	4478      	add	r0, pc
    5afa:	f001 eb9a 	blx	7230 <__aeabi_memclr@@Base+0x288>
    5afe:	4824      	ldr	r0, [pc, #144]	@ (5b90 <get_int_value@@Base+0x1658>)
    5b00:	2100      	movs	r1, #0
    5b02:	4478      	add	r0, pc
    5b04:	f001 ebbc 	blx	7280 <__aeabi_memclr@@Base+0x2d8>
    5b08:	ac0e      	add	r4, sp, #56	@ 0x38
    5b0a:	4620      	mov	r0, r4
    5b0c:	f001 ebc0 	blx	7290 <__aeabi_memclr@@Base+0x2e8>
    5b10:	a808      	add	r0, sp, #32
    5b12:	f001 ebbe 	blx	7290 <__aeabi_memclr@@Base+0x2e8>
    5b16:	a802      	add	r0, sp, #8
    5b18:	f001 ebba 	blx	7290 <__aeabi_memclr@@Base+0x2e8>
    5b1c:	481d      	ldr	r0, [pc, #116]	@ (5b94 <get_int_value@@Base+0x165c>)
    5b1e:	4621      	mov	r1, r4
    5b20:	2300      	movs	r3, #0
    5b22:	4478      	add	r0, pc
    5b24:	7006      	strb	r6, [r0, #0]
    5b26:	a801      	add	r0, sp, #4
    5b28:	4a1b      	ldr	r2, [pc, #108]	@ (5b98 <get_int_value@@Base+0x1660>)
    5b2a:	447a      	add	r2, pc
    5b2c:	f001 ebb8 	blx	72a0 <__aeabi_memclr@@Base+0x2f8>
    5b30:	b138      	cbz	r0, 5b42 <get_int_value@@Base+0x160a>
    5b32:	491a      	ldr	r1, [pc, #104]	@ (5b9c <get_int_value@@Base+0x1664>)
    5b34:	2003      	movs	r0, #3
    5b36:	4479      	add	r1, pc
    5b38:	f001 ead2 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5b3c:	2002      	movs	r0, #2
    5b3e:	f7ff f9db 	bl	4ef8 <get_int_value@@Base+0x9c0>
    5b42:	4817      	ldr	r0, [pc, #92]	@ (5ba0 <get_int_value@@Base+0x1668>)
    5b44:	2101      	movs	r1, #1
    5b46:	2300      	movs	r3, #0
    5b48:	4478      	add	r0, pc
    5b4a:	7001      	strb	r1, [r0, #0]
    5b4c:	a908      	add	r1, sp, #32
    5b4e:	4a15      	ldr	r2, [pc, #84]	@ (5ba4 <get_int_value@@Base+0x166c>)
    5b50:	4668      	mov	r0, sp
    5b52:	447a      	add	r2, pc
    5b54:	f001 eba4 	blx	72a0 <__aeabi_memclr@@Base+0x2f8>
    5b58:	b138      	cbz	r0, 5b6a <get_int_value@@Base+0x1632>
    5b5a:	4913      	ldr	r1, [pc, #76]	@ (5ba8 <get_int_value@@Base+0x1670>)
    5b5c:	2003      	movs	r0, #3
    5b5e:	4479      	add	r1, pc
    5b60:	f001 eabe 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5b64:	2002      	movs	r0, #2
    5b66:	f7ff f9c7 	bl	4ef8 <get_int_value@@Base+0x9c0>
    5b6a:	6828      	ldr	r0, [r5, #0]
    5b6c:	9915      	ldr	r1, [sp, #84]	@ 0x54
    5b6e:	1a40      	subs	r0, r0, r1
    5b70:	d101      	bne.n	5b76 <get_int_value@@Base+0x163e>
    5b72:	b016      	add	sp, #88	@ 0x58
    5b74:	bd70      	pop	{r4, r5, r6, pc}
    5b76:	f001 ea8c 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    5b7a:	bf00      	nop
    5b7c:	30d4      	adds	r0, #212	@ 0xd4
    5b7e:	0000      	movs	r0, r0
    5b80:	434c      	muls	r4, r1
    5b82:	0000      	movs	r0, r0
    5b84:	4354      	muls	r4, r2
    5b86:	0000      	movs	r0, r0
    5b88:	432e      	orrs	r6, r5
    5b8a:	0000      	movs	r0, r0
    5b8c:	4320      	orrs	r0, r4
    5b8e:	0000      	movs	r0, r0
    5b90:	431e      	orrs	r6, r3
    5b92:	0000      	movs	r0, r0
    5b94:	4306      	orrs	r6, r0
    5b96:	0000      	movs	r0, r0
    5b98:	007f      	lsls	r7, r7, #1
    5b9a:	0000      	movs	r0, r0
    5b9c:	cf63      	ldmia	r7!, {r0, r1, r5, r6}
    5b9e:	ffff 42e4 	vmlal.u<illegal width 64>	q10, d31, d20[0]
    5ba2:	0000      	movs	r0, r0
    5ba4:	0173      	lsls	r3, r6, #5
    5ba6:	0000      	movs	r0, r0
    5ba8:	cddf      	ldmia	r5!, {r0, r1, r2, r3, r4, r6, r7}
    5baa:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    5bae:	4ff0      	ldr	r7, [pc, #960]	@ (5f70 <get_int_value@@Base+0x1a38>)
    5bb0:	f2ad 4d04 	subw	sp, sp, #1028	@ 0x404
    5bb4:	483d      	ldr	r0, [pc, #244]	@ (5cac <get_int_value@@Base+0x1774>)
    5bb6:	f44f 6180 	mov.w	r1, #1024	@ 0x400
    5bba:	4478      	add	r0, pc
    5bbc:	6804      	ldr	r4, [r0, #0]
    5bbe:	6820      	ldr	r0, [r4, #0]
    5bc0:	f8cd 0400 	str.w	r0, [sp, #1024]	@ 0x400
    5bc4:	4668      	mov	r0, sp
    5bc6:	f001 e9f0 	blx	6fa8 <__aeabi_memclr@@Base>
    5bca:	f001 ec22 	blx	7410 <__aeabi_memclr@@Base+0x468>
    5bce:	2800      	cmp	r0, #0
    5bd0:	d05b      	beq.n	5c8a <get_int_value@@Base+0x1752>
    5bd2:	4d37      	ldr	r5, [pc, #220]	@ (5cb0 <get_int_value@@Base+0x1778>)
    5bd4:	4e37      	ldr	r6, [pc, #220]	@ (5cb4 <get_int_value@@Base+0x177c>)
    5bd6:	4f38      	ldr	r7, [pc, #224]	@ (5cb8 <get_int_value@@Base+0x1780>)
    5bd8:	4838      	ldr	r0, [pc, #224]	@ (5cbc <get_int_value@@Base+0x1784>)
    5bda:	466c      	mov	r4, sp
    5bdc:	4478      	add	r0, pc
    5bde:	447d      	add	r5, pc
    5be0:	447e      	add	r6, pc
    5be2:	447f      	add	r7, pc
    5be4:	4683      	mov	fp, r0
    5be6:	4836      	ldr	r0, [pc, #216]	@ (5cc0 <get_int_value@@Base+0x1788>)
    5be8:	4478      	add	r0, pc
    5bea:	4680      	mov	r8, r0
    5bec:	4620      	mov	r0, r4
    5bee:	f240 31ff 	movw	r1, #1023	@ 0x3ff
    5bf2:	f001 ec16 	blx	7420 <__aeabi_memclr@@Base+0x478>
    5bf6:	2801      	cmp	r0, #1
    5bf8:	dbf8      	blt.n	5bec <get_int_value@@Base+0x16b4>
    5bfa:	2003      	movs	r0, #3
    5bfc:	4629      	mov	r1, r5
    5bfe:	4622      	mov	r2, r4
    5c00:	f001 ea6e 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5c04:	4620      	mov	r0, r4
    5c06:	4631      	mov	r1, r6
    5c08:	f001 ebea 	blx	73e0 <__aeabi_memclr@@Base+0x438>
    5c0c:	2800      	cmp	r0, #0
    5c0e:	d0ed      	beq.n	5bec <get_int_value@@Base+0x16b4>
    5c10:	f7ff fe6a 	bl	58e8 <get_int_value@@Base+0x13b0>
    5c14:	b1a8      	cbz	r0, 5c42 <get_int_value@@Base+0x170a>
    5c16:	4638      	mov	r0, r7
    5c18:	f7fe fc8e 	bl	4538 <get_int_value@@Base>
    5c1c:	285a      	cmp	r0, #90	@ 0x5a
    5c1e:	db14      	blt.n	5c4a <get_int_value@@Base+0x1712>
    5c20:	4658      	mov	r0, fp
    5c22:	46b1      	mov	r9, r6
    5c24:	463e      	mov	r6, r7
    5c26:	465f      	mov	r7, fp
    5c28:	f001 eaa2 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    5c2c:	2101      	movs	r1, #1
    5c2e:	4658      	mov	r0, fp
    5c30:	4637      	mov	r7, r6
    5c32:	464e      	mov	r6, r9
    5c34:	f8c8 1000 	str.w	r1, [r8]
    5c38:	f001 eaa2 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    5c3c:	f7fe fe8e 	bl	495c <get_int_value@@Base+0x424>
    5c40:	e7d4      	b.n	5bec <get_int_value@@Base+0x16b4>
    5c42:	2008      	movs	r0, #8
    5c44:	f7ff f958 	bl	4ef8 <get_int_value@@Base+0x9c0>
    5c48:	e7d0      	b.n	5bec <get_int_value@@Base+0x16b4>
    5c4a:	f8d8 0000 	ldr.w	r0, [r8]
    5c4e:	46a9      	mov	r9, r5
    5c50:	46ba      	mov	sl, r7
    5c52:	4645      	mov	r5, r8
    5c54:	2802      	cmp	r0, #2
    5c56:	d008      	beq.n	5c6a <get_int_value@@Base+0x1732>
    5c58:	4658      	mov	r0, fp
    5c5a:	465f      	mov	r7, fp
    5c5c:	f001 ea88 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    5c60:	2002      	movs	r0, #2
    5c62:	6028      	str	r0, [r5, #0]
    5c64:	4658      	mov	r0, fp
    5c66:	f001 ea8c 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    5c6a:	4658      	mov	r0, fp
    5c6c:	462f      	mov	r7, r5
    5c6e:	465d      	mov	r5, fp
    5c70:	f001 ea7e 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    5c74:	683f      	ldr	r7, [r7, #0]
    5c76:	4658      	mov	r0, fp
    5c78:	f001 ea82 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    5c7c:	2f02      	cmp	r7, #2
    5c7e:	4657      	mov	r7, sl
    5c80:	464d      	mov	r5, r9
    5c82:	d1b3      	bne.n	5bec <get_int_value@@Base+0x16b4>
    5c84:	f7fe ff4a 	bl	4b1c <get_int_value@@Base+0x5e4>
    5c88:	e7b0      	b.n	5bec <get_int_value@@Base+0x16b4>
    5c8a:	490e      	ldr	r1, [pc, #56]	@ (5cc4 <get_int_value@@Base+0x178c>)
    5c8c:	2003      	movs	r0, #3
    5c8e:	4479      	add	r1, pc
    5c90:	f001 ea26 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5c94:	6820      	ldr	r0, [r4, #0]
    5c96:	f8dd 1400 	ldr.w	r1, [sp, #1024]	@ 0x400
    5c9a:	1a40      	subs	r0, r0, r1
    5c9c:	d104      	bne.n	5ca8 <get_int_value@@Base+0x1770>
    5c9e:	2000      	movs	r0, #0
    5ca0:	f20d 4d04 	addw	sp, sp, #1028	@ 0x404
    5ca4:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    5ca8:	f001 e9f2 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    5cac:	2fb6      	cmp	r7, #182	@ 0xb6
    5cae:	0000      	movs	r0, r0
    5cb0:	d01d      	beq.n	5cee <get_int_value@@Base+0x17b6>
    5cb2:	ffff d1f6 	vsra.u64	<illegal reg q14.5>, q11, #1
    5cb6:	ffff d59e 	vsli.64	d29, d14, #63	@ 0x3f
    5cba:	ffff 4240 	vmlal.u<illegal width 64>	q10, d15, d0[0]
    5cbe:	0000      	movs	r0, r0
    5cc0:	4248      	negs	r0, r1
    5cc2:	0000      	movs	r0, r0
    5cc4:	cae1      	ldmia	r2!, {r0, r5, r6, r7}
    5cc6:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    5cca:	4ff0      	ldr	r7, [pc, #960]	@ (608c <get_int_value@@Base+0x1b54>)
    5ccc:	b081      	sub	sp, #4
    5cce:	ed2d 8b04 	vpush	{d8-d9}
    5cd2:	b09c      	sub	sp, #112	@ 0x70
    5cd4:	ef80 8050 	vmov.i32	q4, #0	@ 0x00000000
    5cd8:	a80a      	add	r0, sp, #40	@ 0x28
    5cda:	2500      	movs	r5, #0
    5cdc:	f900 8acd 	vst1.64	{d8-d9}, [r0]!
    5ce0:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    5ce4:	ac12      	add	r4, sp, #72	@ 0x48
    5ce6:	1d20      	adds	r0, r4, #4
    5ce8:	9008      	str	r0, [sp, #32]
    5cea:	4997      	ldr	r1, [pc, #604]	@ (5f48 <get_int_value@@Base+0x1a10>)
    5cec:	4e97      	ldr	r6, [pc, #604]	@ (5f4c <get_int_value@@Base+0x1a14>)
    5cee:	4898      	ldr	r0, [pc, #608]	@ (5f50 <get_int_value@@Base+0x1a18>)
    5cf0:	4478      	add	r0, pc
    5cf2:	4479      	add	r1, pc
    5cf4:	447e      	add	r6, pc
    5cf6:	9003      	str	r0, [sp, #12]
    5cf8:	4896      	ldr	r0, [pc, #600]	@ (5f54 <get_int_value@@Base+0x1a1c>)
    5cfa:	4478      	add	r0, pc
    5cfc:	9002      	str	r0, [sp, #8]
    5cfe:	4896      	ldr	r0, [pc, #600]	@ (5f58 <get_int_value@@Base+0x1a20>)
    5d00:	4478      	add	r0, pc
    5d02:	9009      	str	r0, [sp, #36]	@ 0x24
    5d04:	4895      	ldr	r0, [pc, #596]	@ (5f5c <get_int_value@@Base+0x1a24>)
    5d06:	4478      	add	r0, pc
    5d08:	9007      	str	r0, [sp, #28]
    5d0a:	4895      	ldr	r0, [pc, #596]	@ (5f60 <get_int_value@@Base+0x1a28>)
    5d0c:	e9cd 1604 	strd	r1, r6, [sp, #16]
    5d10:	4478      	add	r0, pc
    5d12:	9006      	str	r0, [sp, #24]
    5d14:	2003      	movs	r0, #3
    5d16:	f001 e9e4 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5d1a:	7830      	ldrb	r0, [r6, #0]
    5d1c:	2801      	cmp	r0, #1
    5d1e:	d12b      	bne.n	5d78 <get_int_value@@Base+0x1840>
    5d20:	4620      	mov	r0, r4
    5d22:	2100      	movs	r1, #0
    5d24:	e9cd 5512 	strd	r5, r5, [sp, #72]	@ 0x48
    5d28:	f001 e9e2 	blx	70f0 <__aeabi_memclr@@Base+0x148>
    5d2c:	e9dd 7612 	ldrd	r7, r6, [sp, #72]	@ 0x48
    5d30:	4638      	mov	r0, r7
    5d32:	4631      	mov	r1, r6
    5d34:	f640 32b8 	movw	r2, #3000	@ 0xbb8
    5d38:	f7fe fc8e 	bl	4658 <get_int_value@@Base+0x120>
    5d3c:	b948      	cbnz	r0, 5d52 <get_int_value@@Base+0x181a>
    5d3e:	f7ff fdd3 	bl	58e8 <get_int_value@@Base+0x13b0>
    5d42:	b968      	cbnz	r0, 5d60 <get_int_value@@Base+0x1828>
    5d44:	f640 5040 	movw	r0, #3392	@ 0xd40
    5d48:	f2c0 0003 	movt	r0, #3
    5d4c:	f001 eab8 	blx	72c0 <__aeabi_memclr@@Base+0x318>
    5d50:	e7ee      	b.n	5d30 <get_int_value@@Base+0x17f8>
    5d52:	9903      	ldr	r1, [sp, #12]
    5d54:	2003      	movs	r0, #3
    5d56:	f640 32b8 	movw	r2, #3000	@ 0xbb8
    5d5a:	f001 e9c2 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5d5e:	e003      	b.n	5d68 <get_int_value@@Base+0x1830>
    5d60:	9902      	ldr	r1, [sp, #8]
    5d62:	2003      	movs	r0, #3
    5d64:	f001 e9bc 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5d68:	9805      	ldr	r0, [sp, #20]
    5d6a:	7005      	strb	r5, [r0, #0]
    5d6c:	f24d 6020 	movw	r0, #54816	@ 0xd620
    5d70:	f2c0 0013 	movt	r0, #19
    5d74:	f001 eaa4 	blx	72c0 <__aeabi_memclr@@Base+0x318>
    5d78:	9809      	ldr	r0, [sp, #36]	@ 0x24
    5d7a:	2101      	movs	r1, #1
    5d7c:	7001      	strb	r1, [r0, #0]
    5d7e:	9807      	ldr	r0, [sp, #28]
    5d80:	f7fe fbda 	bl	4538 <get_int_value@@Base>
    5d84:	4626      	mov	r6, r4
    5d86:	f904 8acd 	vst1.64	{d8-d9}, [r4]!
    5d8a:	4680      	mov	r8, r0
    5d8c:	e9cd 551a 	strd	r5, r5, [sp, #104]	@ 0x68
    5d90:	2100      	movs	r1, #0
    5d92:	f904 8acf 	vst1.64	{d8-d9}, [r4]
    5d96:	a81a      	add	r0, sp, #104	@ 0x68
    5d98:	f001 e9aa 	blx	70f0 <__aeabi_memclr@@Base+0x148>
    5d9c:	9906      	ldr	r1, [sp, #24]
    5d9e:	2003      	movs	r0, #3
    5da0:	2200      	movs	r2, #0
    5da2:	f001 e99e 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5da6:	e9dd 9a1a 	ldrd	r9, sl, [sp, #104]	@ 0x68
    5daa:	f44f 52fa 	mov.w	r2, #8000	@ 0x1f40
    5dae:	4648      	mov	r0, r9
    5db0:	4651      	mov	r1, sl
    5db2:	f7fe fc51 	bl	4658 <get_int_value@@Base+0x120>
    5db6:	2800      	cmp	r0, #0
    5db8:	d15f      	bne.n	5e7a <get_int_value@@Base+0x1942>
    5dba:	2700      	movs	r7, #0
    5dbc:	f04f 0b01 	mov.w	fp, #1
    5dc0:	2400      	movs	r4, #0
    5dc2:	f7ff fd91 	bl	58e8 <get_int_value@@Base+0x13b0>
    5dc6:	2800      	cmp	r0, #0
    5dc8:	d057      	beq.n	5e7a <get_int_value@@Base+0x1942>
    5dca:	bba7      	cbnz	r7, 5e36 <get_int_value@@Base+0x18fe>
    5dcc:	9401      	str	r4, [sp, #4]
    5dce:	f001 eb30 	blx	7430 <__aeabi_memclr@@Base+0x488>
    5dd2:	4630      	mov	r0, r6
    5dd4:	4634      	mov	r4, r6
    5dd6:	f000 f8d7 	bl	5f88 <get_int_value@@Base+0x1a50>
    5dda:	4630      	mov	r0, r6
    5ddc:	2102      	movs	r1, #2
    5dde:	f001 e960 	blx	70a0 <__aeabi_memclr@@Base+0xf8>
    5de2:	4607      	mov	r7, r0
    5de4:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    5de8:	dc0a      	bgt.n	5e00 <get_int_value@@Base+0x18c8>
    5dea:	f001 eaa2 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5dee:	6800      	ldr	r0, [r0, #0]
    5df0:	f001 eaa6 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5df4:	495b      	ldr	r1, [pc, #364]	@ (5f64 <get_int_value@@Base+0x1a2c>)
    5df6:	4602      	mov	r2, r0
    5df8:	2003      	movs	r0, #3
    5dfa:	4479      	add	r1, pc
    5dfc:	f001 e970 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5e00:	4638      	mov	r0, r7
    5e02:	f244 6111 	movw	r1, #17937	@ 0x4611
    5e06:	2200      	movs	r2, #0
    5e08:	f001 eae2 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    5e0c:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    5e10:	dc0a      	bgt.n	5e28 <get_int_value@@Base+0x18f0>
    5e12:	f001 ea8e 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5e16:	6800      	ldr	r0, [r0, #0]
    5e18:	f001 ea92 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5e1c:	4952      	ldr	r1, [pc, #328]	@ (5f68 <get_int_value@@Base+0x1a30>)
    5e1e:	4602      	mov	r2, r0
    5e20:	2003      	movs	r0, #3
    5e22:	4479      	add	r1, pc
    5e24:	f001 e95c 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5e28:	9c01      	ldr	r4, [sp, #4]
    5e2a:	2f00      	cmp	r7, #0
    5e2c:	d402      	bmi.n	5e34 <get_int_value@@Base+0x18fc>
    5e2e:	4638      	mov	r0, r7
    5e30:	f001 e946 	blx	70c0 <__aeabi_memclr@@Base+0x118>
    5e34:	2701      	movs	r7, #1
    5e36:	4640      	mov	r0, r8
    5e38:	4659      	mov	r1, fp
    5e3a:	f7ff f827 	bl	4e8c <get_int_value@@Base+0x954>
    5e3e:	b964      	cbnz	r4, 5e5a <get_int_value@@Base+0x1922>
    5e40:	f44f 707a 	mov.w	r0, #1000	@ 0x3e8
    5e44:	f001 ea3c 	blx	72c0 <__aeabi_memclr@@Base+0x318>
    5e48:	f7ff fcc2 	bl	57d0 <get_int_value@@Base+0x1298>
    5e4c:	4947      	ldr	r1, [pc, #284]	@ (5f6c <get_int_value@@Base+0x1a34>)
    5e4e:	2003      	movs	r0, #3
    5e50:	2200      	movs	r2, #0
    5e52:	4479      	add	r1, pc
    5e54:	f001 e944 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5e58:	2401      	movs	r4, #1
    5e5a:	f640 5040 	movw	r0, #3392	@ 0xd40
    5e5e:	f2c0 0003 	movt	r0, #3
    5e62:	f001 ea2e 	blx	72c0 <__aeabi_memclr@@Base+0x318>
    5e66:	4648      	mov	r0, r9
    5e68:	4651      	mov	r1, sl
    5e6a:	f44f 52fa 	mov.w	r2, #8000	@ 0x1f40
    5e6e:	f7fe fbf3 	bl	4658 <get_int_value@@Base+0x120>
    5e72:	f10b 0b01 	add.w	fp, fp, #1
    5e76:	2800      	cmp	r0, #0
    5e78:	d0a3      	beq.n	5dc2 <get_int_value@@Base+0x188a>
    5e7a:	9808      	ldr	r0, [sp, #32]
    5e7c:	4631      	mov	r1, r6
    5e7e:	4634      	mov	r4, r6
    5e80:	f900 8a8d 	vst1.32	{d8-d9}, [r0]!
    5e84:	7005      	strb	r5, [r0, #0]
    5e86:	483a      	ldr	r0, [pc, #232]	@ (5f70 <get_int_value@@Base+0x1a38>)
    5e88:	4478      	add	r0, pc
    5e8a:	6800      	ldr	r0, [r0, #0]
    5e8c:	3008      	adds	r0, #8
    5e8e:	9012      	str	r0, [sp, #72]	@ 0x48
    5e90:	2000      	movs	r0, #0
    5e92:	f7fe fccf 	bl	4834 <get_int_value@@Base+0x2fc>
    5e96:	4640      	mov	r0, r8
    5e98:	2101      	movs	r1, #1
    5e9a:	f7fe fff7 	bl	4e8c <get_int_value@@Base+0x954>
    5e9e:	ae0a      	add	r6, sp, #40	@ 0x28
    5ea0:	4630      	mov	r0, r6
    5ea2:	f000 f871 	bl	5f88 <get_int_value@@Base+0x1a50>
    5ea6:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    5eaa:	dd3f      	ble.n	5f2c <get_int_value@@Base+0x19f4>
    5eac:	4630      	mov	r0, r6
    5eae:	2102      	movs	r1, #2
    5eb0:	f001 e8f6 	blx	70a0 <__aeabi_memclr@@Base+0xf8>
    5eb4:	4607      	mov	r7, r0
    5eb6:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    5eba:	dc0a      	bgt.n	5ed2 <get_int_value@@Base+0x199a>
    5ebc:	f001 ea38 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5ec0:	6800      	ldr	r0, [r0, #0]
    5ec2:	f001 ea3e 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5ec6:	492b      	ldr	r1, [pc, #172]	@ (5f74 <get_int_value@@Base+0x1a3c>)
    5ec8:	4602      	mov	r2, r0
    5eca:	2003      	movs	r0, #3
    5ecc:	4479      	add	r1, pc
    5ece:	f001 e908 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5ed2:	4638      	mov	r0, r7
    5ed4:	f244 6111 	movw	r1, #17937	@ 0x4611
    5ed8:	2204      	movs	r2, #4
    5eda:	f001 ea7a 	blx	73d0 <__aeabi_memclr@@Base+0x428>
    5ede:	f1b0 3fff 	cmp.w	r0, #4294967295	@ 0xffffffff
    5ee2:	dc0a      	bgt.n	5efa <get_int_value@@Base+0x19c2>
    5ee4:	f001 ea24 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5ee8:	6800      	ldr	r0, [r0, #0]
    5eea:	f001 ea2a 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5eee:	4922      	ldr	r1, [pc, #136]	@ (5f78 <get_int_value@@Base+0x1a40>)
    5ef0:	4602      	mov	r2, r0
    5ef2:	2003      	movs	r0, #3
    5ef4:	4479      	add	r1, pc
    5ef6:	f001 e8f4 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5efa:	2f00      	cmp	r7, #0
    5efc:	d402      	bmi.n	5f04 <get_int_value@@Base+0x19cc>
    5efe:	4638      	mov	r0, r7
    5f00:	f001 e8de 	blx	70c0 <__aeabi_memclr@@Base+0x118>
    5f04:	f001 ea9c 	blx	7440 <__aeabi_memclr@@Base+0x498>
    5f08:	9809      	ldr	r0, [sp, #36]	@ 0x24
    5f0a:	7005      	strb	r5, [r0, #0]
    5f0c:	4e1b      	ldr	r6, [pc, #108]	@ (5f7c <get_int_value@@Base+0x1a44>)
    5f0e:	447e      	add	r6, pc
    5f10:	4630      	mov	r0, r6
    5f12:	f001 e92e 	blx	7170 <__aeabi_memclr@@Base+0x1c8>
    5f16:	481a      	ldr	r0, [pc, #104]	@ (5f80 <get_int_value@@Base+0x1a48>)
    5f18:	4631      	mov	r1, r6
    5f1a:	4478      	add	r0, pc
    5f1c:	f001 e9c8 	blx	72b0 <__aeabi_memclr@@Base+0x308>
    5f20:	4630      	mov	r0, r6
    5f22:	f001 e92e 	blx	7180 <__aeabi_memclr@@Base+0x1d8>
    5f26:	e9dd 1604 	ldrd	r1, r6, [sp, #16]
    5f2a:	e6f3      	b.n	5d14 <get_int_value@@Base+0x17dc>
    5f2c:	f001 ea00 	blx	7330 <__aeabi_memclr@@Base+0x388>
    5f30:	6800      	ldr	r0, [r0, #0]
    5f32:	f001 ea06 	blx	7340 <__aeabi_memclr@@Base+0x398>
    5f36:	4913      	ldr	r1, [pc, #76]	@ (5f84 <get_int_value@@Base+0x1a4c>)
    5f38:	4602      	mov	r2, r0
    5f3a:	2003      	movs	r0, #3
    5f3c:	4479      	add	r1, pc
    5f3e:	f001 e8d0 	blx	70e0 <__aeabi_memclr@@Base+0x138>
    5f42:	2000      	movs	r0, #0
    5f44:	f001 ea84 	blx	7450 <__aeabi_memclr@@Base+0x4a8>
    5f48:	d2b3      	bcs.n	5eb2 <get_int_value@@Base+0x197a>
    5f4a:	ffff 4138 	vsra.u32	d20, d24, #1
    5f4e:	0000      	movs	r0, r0
    5f50:	d065      	beq.n	601e <get_int_value@@Base+0x1ae6>
    5f52:	ffff cbed 	vtbx.8	d28, {d31-<overflow reg d34}, d29
    5f56:	ffff 4128 	vaddw.u<illegal width 64>	q10, <illegal reg q7.5>, d24
    5f5a:	0000      	movs	r0, r0
    5f5c:	d47a      	bmi.n	6054 <get_int_value@@Base+0x1b1c>
    5f5e:	ffff ca80 	vtbl.8	d28, {d31-<overflow reg d33}, d0
    5f62:	ffff cb6c 	vtbx.8	d28, {d15-d18}, d28
    5f66:	ffff d30e 	vsubw.u<illegal width 64>	<illegal reg q14.5>, <illegal reg q7.5>, d14
    5f6a:	ffff d466 	vmls.i<illegal width 64>	<illegal reg q14.5>, <illegal reg q7.5>, d22[0]
    5f6e:	ffff 2cf0 			@ <UNDEFINED> instruction: 0xffff2cf0
    5f72:	0000      	movs	r0, r0
    5f74:	ca9a      	ldmia	r2!, {r1, r3, r4, r7}
    5f76:	ffff d0d6 	vshr.u64	<illegal reg q14.5>, q3, #1
    5f7a:	ffff 3f0a 			@ <UNDEFINED> instruction: 0xffff3f0a
    5f7e:	0000      	movs	r0, r0
    5f80:	3f06      	subs	r7, #6
    5f82:	0000      	movs	r0, r0
    5f84:	cb86      	ldmia	r3!, {r1, r2, r7}
    5f86:	ffff b510 	vsli.32	d27, d0, #31
    5f8a:	b082      	sub	sp, #8
    5f8c:	4909      	ldr	r1, [pc, #36]	@ (5fb4 <get_int_value@@Base+0x1a7c>)
    5f8e:	4479      	add	r1, pc
    5f90:	680c      	ldr	r4, [r1, #0]
    5f92:	6821      	ldr	r1, [r4, #0]
    5f94:	9101      	str	r1, [sp, #4]
    5f96:	ab04      	add	r3, sp, #16
    5f98:	2120      	movs	r1, #32
    5f9a:	9300      	str	r3, [sp, #0]
    5f9c:	4a06      	ldr	r2, [pc, #24]	@ (5fb8 <get_int_value@@Base+0x1a80>)
    5f9e:	447a      	add	r2, pc
    5fa0:	f001 ea5e 	blx	7460 <__aeabi_memclr@@Base+0x4b8>
    5fa4:	6821      	ldr	r1, [r4, #0]
    5fa6:	9a01      	ldr	r2, [sp, #4]
    5fa8:	1a89      	subs	r1, r1, r2
    5faa:	d101      	bne.n	5fb0 <get_int_value@@Base+0x1a78>
    5fac:	b002      	add	sp, #8
    5fae:	bd10      	pop	{r4, pc}
    5fb0:	f001 e86e 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    5fb4:	2be2      	cmp	r3, #226	@ 0xe2
    5fb6:	0000      	movs	r0, r0
    5fb8:	cdfb      	ldmia	r5, {r0, r1, r3, r4, r5, r6, r7}
    5fba:	ffff 4904 	vtbl.8	d20, {d15-d16}, d4
    5fbe:	2000      	movs	r0, #0
    5fc0:	4479      	add	r1, pc
    5fc2:	6008      	str	r0, [r1, #0]
    5fc4:	4803      	ldr	r0, [pc, #12]	@ (5fd4 <get_int_value@@Base+0x1a9c>)
    5fc6:	4a04      	ldr	r2, [pc, #16]	@ (5fd8 <get_int_value@@Base+0x1aa0>)
    5fc8:	4478      	add	r0, pc
    5fca:	447a      	add	r2, pc
    5fcc:	f000 bff8 	b.w	6fc0 <__aeabi_memclr@@Base+0x18>
    5fd0:	3e64      	subs	r6, #100	@ 0x64
    5fd2:	0000      	movs	r0, r0
    5fd4:	e6e9      	b.n	5daa <get_int_value@@Base+0x1872>
    5fd6:	ffff 3e0e 			@ <UNDEFINED> instruction: 0xffff3e0e
    5fda:	0000      	movs	r0, r0
    5fdc:	e92d 41f0 	stmdb	sp!, {r4, r5, r6, r7, r8, lr}
    5fe0:	b084      	sub	sp, #16
    5fe2:	4604      	mov	r4, r0
    5fe4:	4849      	ldr	r0, [pc, #292]	@ (610c <get_int_value@@Base+0x1bd4>)
    5fe6:	2200      	movs	r2, #0
    5fe8:	4478      	add	r0, pc
    5fea:	6807      	ldr	r7, [r0, #0]
    5fec:	6838      	ldr	r0, [r7, #0]
    5fee:	9003      	str	r0, [sp, #12]
    5ff0:	2000      	movs	r0, #0
    5ff2:	6020      	str	r0, [r4, #0]
    5ff4:	4620      	mov	r0, r4
    5ff6:	4946      	ldr	r1, [pc, #280]	@ (6110 <get_int_value@@Base+0x1bd8>)
    5ff8:	4479      	add	r1, pc
    5ffa:	f000 f8a1 	bl	6140 <get_int_value@@Base+0x1c08>
    5ffe:	6820      	ldr	r0, [r4, #0]
    6000:	bb58      	cbnz	r0, 605a <get_int_value@@Base+0x1b22>
    6002:	4e44      	ldr	r6, [pc, #272]	@ (6114 <get_int_value@@Base+0x1bdc>)
    6004:	2002      	movs	r0, #2
    6006:	447e      	add	r6, pc
    6008:	4631      	mov	r1, r6
    600a:	f001 ea32 	blx	7470 <__aeabi_memclr@@Base+0x4c8>
    600e:	bb58      	cbnz	r0, 6068 <get_int_value@@Base+0x1b30>
    6010:	6820      	ldr	r0, [r4, #0]
    6012:	b130      	cbz	r0, 6022 <get_int_value@@Base+0x1aea>
    6014:	6801      	ldr	r1, [r0, #0]
    6016:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    601a:	4408      	add	r0, r1
    601c:	4621      	mov	r1, r4
    601e:	f001 e870 	blx	7100 <__aeabi_memclr@@Base+0x158>
    6022:	2000      	movs	r0, #0
    6024:	2200      	movs	r2, #0
    6026:	6020      	str	r0, [r4, #0]
    6028:	4620      	mov	r0, r4
    602a:	493f      	ldr	r1, [pc, #252]	@ (6128 <get_int_value@@Base+0x1bf0>)
    602c:	4479      	add	r1, pc
    602e:	f000 f887 	bl	6140 <get_int_value@@Base+0x1c08>
    6032:	6820      	ldr	r0, [r4, #0]
    6034:	b988      	cbnz	r0, 605a <get_int_value@@Base+0x1b22>
    6036:	4e3d      	ldr	r6, [pc, #244]	@ (612c <get_int_value@@Base+0x1bf4>)
    6038:	2002      	movs	r0, #2
    603a:	447e      	add	r6, pc
    603c:	4631      	mov	r1, r6
    603e:	f001 ea18 	blx	7470 <__aeabi_memclr@@Base+0x4c8>
    6042:	bbc8      	cbnz	r0, 60b8 <get_int_value@@Base+0x1b80>
    6044:	6820      	ldr	r0, [r4, #0]
    6046:	b130      	cbz	r0, 6056 <get_int_value@@Base+0x1b1e>
    6048:	6801      	ldr	r1, [r0, #0]
    604a:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    604e:	4408      	add	r0, r1
    6050:	4621      	mov	r1, r4
    6052:	f001 e856 	blx	7100 <__aeabi_memclr@@Base+0x158>
    6056:	2000      	movs	r0, #0
    6058:	6020      	str	r0, [r4, #0]
    605a:	6838      	ldr	r0, [r7, #0]
    605c:	9903      	ldr	r1, [sp, #12]
    605e:	1a40      	subs	r0, r0, r1
    6060:	d152      	bne.n	6108 <get_int_value@@Base+0x1bd0>
    6062:	b004      	add	sp, #16
    6064:	e8bd 81f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, pc}
    6068:	f001 e962 	blx	7330 <__aeabi_memclr@@Base+0x388>
    606c:	4605      	mov	r5, r0
    606e:	f8d0 8000 	ldr.w	r8, [r0]
    6072:	f04f 30ff 	mov.w	r0, #4294967295	@ 0xffffffff
    6076:	2221      	movs	r2, #33	@ 0x21
    6078:	2302      	movs	r3, #2
    607a:	e9cd 6000 	strd	r6, r0, [sp]
    607e:	ae02      	add	r6, sp, #8
    6080:	4925      	ldr	r1, [pc, #148]	@ (6118 <get_int_value@@Base+0x1be0>)
    6082:	4630      	mov	r0, r6
    6084:	4479      	add	r1, pc
    6086:	f001 e9fc 	blx	7480 <__aeabi_memclr@@Base+0x4d8>
    608a:	f001 ea02 	blx	7490 <__aeabi_memclr@@Base+0x4e8>
    608e:	4923      	ldr	r1, [pc, #140]	@ (611c <get_int_value@@Base+0x1be4>)
    6090:	2213      	movs	r2, #19
    6092:	4479      	add	r1, pc
    6094:	f000 f8aa 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    6098:	4921      	ldr	r1, [pc, #132]	@ (6120 <get_int_value@@Base+0x1be8>)
    609a:	2207      	movs	r2, #7
    609c:	4479      	add	r1, pc
    609e:	f000 f8a5 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    60a2:	4920      	ldr	r1, [pc, #128]	@ (6124 <get_int_value@@Base+0x1bec>)
    60a4:	2208      	movs	r2, #8
    60a6:	4479      	add	r1, pc
    60a8:	f000 f8a0 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    60ac:	4630      	mov	r0, r6
    60ae:	f001 e9f8 	blx	74a0 <__aeabi_memclr@@Base+0x4f8>
    60b2:	f8c5 8000 	str.w	r8, [r5]
    60b6:	e7ab      	b.n	6010 <get_int_value@@Base+0x1ad8>
    60b8:	f001 e93a 	blx	7330 <__aeabi_memclr@@Base+0x388>
    60bc:	4605      	mov	r5, r0
    60be:	f8d0 8000 	ldr.w	r8, [r0]
    60c2:	f04f 30ff 	mov.w	r0, #4294967295	@ 0xffffffff
    60c6:	2221      	movs	r2, #33	@ 0x21
    60c8:	2302      	movs	r3, #2
    60ca:	e9cd 6000 	strd	r6, r0, [sp]
    60ce:	ae02      	add	r6, sp, #8
    60d0:	4917      	ldr	r1, [pc, #92]	@ (6130 <get_int_value@@Base+0x1bf8>)
    60d2:	4630      	mov	r0, r6
    60d4:	4479      	add	r1, pc
    60d6:	f001 e9d4 	blx	7480 <__aeabi_memclr@@Base+0x4d8>
    60da:	f001 e9da 	blx	7490 <__aeabi_memclr@@Base+0x4e8>
    60de:	4915      	ldr	r1, [pc, #84]	@ (6134 <get_int_value@@Base+0x1bfc>)
    60e0:	2213      	movs	r2, #19
    60e2:	4479      	add	r1, pc
    60e4:	f000 f882 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    60e8:	4913      	ldr	r1, [pc, #76]	@ (6138 <get_int_value@@Base+0x1c00>)
    60ea:	2206      	movs	r2, #6
    60ec:	4479      	add	r1, pc
    60ee:	f000 f87d 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    60f2:	4912      	ldr	r1, [pc, #72]	@ (613c <get_int_value@@Base+0x1c04>)
    60f4:	2208      	movs	r2, #8
    60f6:	4479      	add	r1, pc
    60f8:	f000 f878 	bl	61ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>
    60fc:	4630      	mov	r0, r6
    60fe:	f001 e9d0 	blx	74a0 <__aeabi_memclr@@Base+0x4f8>
    6102:	f8c5 8000 	str.w	r8, [r5]
    6106:	e79d      	b.n	6044 <get_int_value@@Base+0x1b0c>
    6108:	f000 efc2 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    610c:	2b88      	cmp	r3, #136	@ 0x88
    610e:	0000      	movs	r0, r0
    6110:	d09c      	beq.n	604c <get_int_value@@Base+0x1b14>
    6112:	ffff cb70 			@ <UNDEFINED> instruction: 0xffffcb70
    6116:	ffff cb01 	vtbl.8	d28, {d15-d18}, d1
    611a:	ffff cd56 	vcvt.u16.f16	q14, q3, #1
    611e:	ffff cff8 			@ <UNDEFINED> instruction: 0xffffcff8
    6122:	ffff cdba 			@ <UNDEFINED> instruction: 0xffffcdba
    6126:	ffff cc9b 			@ <UNDEFINED> instruction: 0xffffcc9b
    612a:	ffff cb3c 			@ <UNDEFINED> instruction: 0xffffcb3c
    612e:	ffff cab1 			@ <UNDEFINED> instruction: 0xffffcab1
    6132:	ffff cd06 			@ <UNDEFINED> instruction: 0xffffcd06
    6136:	ffff cbdb 			@ <UNDEFINED> instruction: 0xffffcbdb
    613a:	ffff cd6a 	vqrdmulh.s<illegal width 64>	q14, <illegal reg q7.5>, d26[0]
    613e:	ffff e92d 	vtbl.8	d30, {d15-d16}, d29
    6142:	47f0      	blx	lr
    6144:	b084      	sub	sp, #16
    6146:	4681      	mov	r9, r0
    6148:	4826      	ldr	r0, [pc, #152]	@ (61e4 <get_int_value@@Base+0x1cac>)
    614a:	4690      	mov	r8, r2
    614c:	4478      	add	r0, pc
    614e:	f8d0 a000 	ldr.w	sl, [r0]
    6152:	f8da 0000 	ldr.w	r0, [sl]
    6156:	9003      	str	r0, [sp, #12]
    6158:	2000      	movs	r0, #0
    615a:	e9cd 0000 	strd	r0, r0, [sp]
    615e:	9002      	str	r0, [sp, #8]
    6160:	2900      	cmp	r1, #0
    6162:	4e21      	ldr	r6, [pc, #132]	@ (61e8 <get_int_value@@Base+0x1cb0>)
    6164:	447e      	add	r6, pc
    6166:	bf18      	it	ne
    6168:	460e      	movne	r6, r1
    616a:	4630      	mov	r0, r6
    616c:	f001 e9a0 	blx	74b0 <__aeabi_memclr@@Base+0x508>
    6170:	f110 0f10 	cmn.w	r0, #16
    6174:	d232      	bcs.n	61dc <get_int_value@@Base+0x1ca4>
    6176:	4607      	mov	r7, r0
    6178:	280b      	cmp	r0, #11
    617a:	d206      	bcs.n	618a <get_int_value@@Base+0x1c52>
    617c:	0078      	lsls	r0, r7, #1
    617e:	f88d 0000 	strb.w	r0, [sp]
    6182:	4668      	mov	r0, sp
    6184:	1c44      	adds	r4, r0, #1
    6186:	b967      	cbnz	r7, 61a2 <get_int_value@@Base+0x1c6a>
    6188:	e010      	b.n	61ac <get_int_value@@Base+0x1c74>
    618a:	f107 0010 	add.w	r0, r7, #16
    618e:	f020 050f 	bic.w	r5, r0, #15
    6192:	4628      	mov	r0, r5
    6194:	f001 e994 	blx	74c0 <__aeabi_memclr@@Base+0x518>
    6198:	4604      	mov	r4, r0
    619a:	e9cd 7001 	strd	r7, r0, [sp, #4]
    619e:	1c68      	adds	r0, r5, #1
    61a0:	9000      	str	r0, [sp, #0]
    61a2:	4620      	mov	r0, r4
    61a4:	4631      	mov	r1, r6
    61a6:	463a      	mov	r2, r7
    61a8:	f000 eef2 	blx	6f90 <__aeabi_memcpy@@Base>
    61ac:	2000      	movs	r0, #0
    61ae:	4669      	mov	r1, sp
    61b0:	4642      	mov	r2, r8
    61b2:	55e0      	strb	r0, [r4, r7]
    61b4:	4648      	mov	r0, r9
    61b6:	f001 e98c 	blx	74d0 <__aeabi_memclr@@Base+0x528>
    61ba:	f89d 0000 	ldrb.w	r0, [sp]
    61be:	07c0      	lsls	r0, r0, #31
    61c0:	d002      	beq.n	61c8 <get_int_value@@Base+0x1c90>
    61c2:	9802      	ldr	r0, [sp, #8]
    61c4:	f000 efe4 	blx	7190 <__aeabi_memclr@@Base+0x1e8>
    61c8:	f8da 0000 	ldr.w	r0, [sl]
    61cc:	9903      	ldr	r1, [sp, #12]
    61ce:	1a40      	subs	r0, r0, r1
    61d0:	d102      	bne.n	61d8 <get_int_value@@Base+0x1ca0>
    61d2:	b004      	add	sp, #16
    61d4:	e8bd 87f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, pc}
    61d8:	f000 ef5a 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    61dc:	4668      	mov	r0, sp
    61de:	f001 e980 	blx	74e0 <__aeabi_memclr@@Base+0x538>
    61e2:	bf00      	nop
    61e4:	2a24      	cmp	r2, #36	@ 0x24
    61e6:	0000      	movs	r0, r0
    61e8:	d0fb      	beq.n	61e2 <get_int_value@@Base+0x1caa>
    61ea:	Address 0x61ea is out of bounds.


000061ec <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base>:
    61ec:	e92d 4ff0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, lr}
    61f0:	b087      	sub	sp, #28
    61f2:	4604      	mov	r4, r0
    61f4:	482c      	ldr	r0, [pc, #176]	@ (62a8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbc>)
    61f6:	468a      	mov	sl, r1
    61f8:	4615      	mov	r5, r2
    61fa:	4621      	mov	r1, r4
    61fc:	4478      	add	r0, pc
    61fe:	f8d0 b000 	ldr.w	fp, [r0]
    6202:	f8db 0000 	ldr.w	r0, [fp]
    6206:	9006      	str	r0, [sp, #24]
    6208:	2000      	movs	r0, #0
    620a:	e9cd 0002 	strd	r0, r0, [sp, #8]
    620e:	a802      	add	r0, sp, #8
    6210:	f001 e96e 	blx	74f0 <__aeabi_memclr@@Base+0x548>
    6214:	f89d 0008 	ldrb.w	r0, [sp, #8]
    6218:	b3c0      	cbz	r0, 628c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa0>
    621a:	6820      	ldr	r0, [r4, #0]
    621c:	eb0a 0905 	add.w	r9, sl, r5
    6220:	4655      	mov	r5, sl
    6222:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    6226:	1827      	adds	r7, r4, r0
    6228:	6878      	ldr	r0, [r7, #4]
    622a:	6cfe      	ldr	r6, [r7, #76]	@ 0x4c
    622c:	f8d7 8018 	ldr.w	r8, [r7, #24]
    6230:	f000 00b0 	and.w	r0, r0, #176	@ 0xb0
    6234:	2820      	cmp	r0, #32
    6236:	bf08      	it	eq
    6238:	464d      	moveq	r5, r9
    623a:	1c70      	adds	r0, r6, #1
    623c:	d113      	bne.n	6266 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x7a>
    623e:	ae05      	add	r6, sp, #20
    6240:	4639      	mov	r1, r7
    6242:	4630      	mov	r0, r6
    6244:	f001 e95c 	blx	7500 <__aeabi_memclr@@Base+0x558>
    6248:	4818      	ldr	r0, [pc, #96]	@ (62ac <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc0>)
    624a:	4478      	add	r0, pc
    624c:	6801      	ldr	r1, [r0, #0]
    624e:	4630      	mov	r0, r6
    6250:	f001 e95e 	blx	7510 <__aeabi_memclr@@Base+0x568>
    6254:	6801      	ldr	r1, [r0, #0]
    6256:	69ca      	ldr	r2, [r1, #28]
    6258:	2120      	movs	r1, #32
    625a:	4790      	blx	r2
    625c:	4606      	mov	r6, r0
    625e:	a805      	add	r0, sp, #20
    6260:	f001 e95e 	blx	7520 <__aeabi_memclr@@Base+0x578>
    6264:	64fe      	str	r6, [r7, #76]	@ 0x4c
    6266:	b2f0      	uxtb	r0, r6
    6268:	4651      	mov	r1, sl
    626a:	462a      	mov	r2, r5
    626c:	464b      	mov	r3, r9
    626e:	e9cd 7000 	strd	r7, r0, [sp]
    6272:	4640      	mov	r0, r8
    6274:	f000 f81c 	bl	62b0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc4>
    6278:	b940      	cbnz	r0, 628c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa0>
    627a:	6820      	ldr	r0, [r4, #0]
    627c:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    6280:	4420      	add	r0, r4
    6282:	6901      	ldr	r1, [r0, #16]
    6284:	f041 0105 	orr.w	r1, r1, #5
    6288:	f001 e952 	blx	7530 <__aeabi_memclr@@Base+0x588>
    628c:	a802      	add	r0, sp, #8
    628e:	f001 e958 	blx	7540 <__aeabi_memclr@@Base+0x598>
    6292:	f8db 0000 	ldr.w	r0, [fp]
    6296:	9906      	ldr	r1, [sp, #24]
    6298:	1a40      	subs	r0, r0, r1
    629a:	d103      	bne.n	62a4 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb8>
    629c:	4620      	mov	r0, r4
    629e:	b007      	add	sp, #28
    62a0:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    62a4:	f000 eef4 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    62a8:	2974      	cmp	r1, #116	@ 0x74
    62aa:	0000      	movs	r0, r0
    62ac:	293e      	cmp	r1, #62	@ 0x3e
    62ae:	0000      	movs	r0, r0
    62b0:	e92d 4ff0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, lr}
    62b4:	b085      	sub	sp, #20
    62b6:	4604      	mov	r4, r0
    62b8:	483b      	ldr	r0, [pc, #236]	@ (63a8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1bc>)
    62ba:	2700      	movs	r7, #0
    62bc:	2c00      	cmp	r4, #0
    62be:	4478      	add	r0, pc
    62c0:	6805      	ldr	r5, [r0, #0]
    62c2:	6828      	ldr	r0, [r5, #0]
    62c4:	9004      	str	r0, [sp, #16]
    62c6:	d064      	beq.n	6392 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1a6>
    62c8:	f8dd 8038 	ldr.w	r8, [sp, #56]	@ 0x38
    62cc:	4693      	mov	fp, r2
    62ce:	1a58      	subs	r0, r3, r1
    62d0:	4699      	mov	r9, r3
    62d2:	ebab 0601 	sub.w	r6, fp, r1
    62d6:	f8d8 200c 	ldr.w	r2, [r8, #12]
    62da:	1a10      	subs	r0, r2, r0
    62dc:	bfc8      	it	gt
    62de:	4607      	movgt	r7, r0
    62e0:	2e01      	cmp	r6, #1
    62e2:	db06      	blt.n	62f2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x106>
    62e4:	6820      	ldr	r0, [r4, #0]
    62e6:	4632      	mov	r2, r6
    62e8:	6b03      	ldr	r3, [r0, #48]	@ 0x30
    62ea:	4620      	mov	r0, r4
    62ec:	4798      	blx	r3
    62ee:	42b0      	cmp	r0, r6
    62f0:	d14f      	bne.n	6392 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1a6>
    62f2:	2f01      	cmp	r7, #1
    62f4:	db3d      	blt.n	6372 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x186>
    62f6:	990f      	ldr	r1, [sp, #60]	@ 0x3c
    62f8:	2000      	movs	r0, #0
    62fa:	2f0b      	cmp	r7, #11
    62fc:	e9cd 0000 	strd	r0, r0, [sp]
    6300:	9002      	str	r0, [sp, #8]
    6302:	d207      	bcs.n	6314 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x128>
    6304:	46ea      	mov	sl, sp
    6306:	0078      	lsls	r0, r7, #1
    6308:	230b      	movs	r3, #11
    630a:	f10a 0601 	add.w	r6, sl, #1
    630e:	f88d 0000 	strb.w	r0, [sp]
    6312:	e011      	b.n	6338 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x14c>
    6314:	f107 0010 	add.w	r0, r7, #16
    6318:	460e      	mov	r6, r1
    631a:	f020 0a0f 	bic.w	sl, r0, #15
    631e:	4650      	mov	r0, sl
    6320:	f001 e8ce 	blx	74c0 <__aeabi_memclr@@Base+0x518>
    6324:	4631      	mov	r1, r6
    6326:	4606      	mov	r6, r0
    6328:	e9cd 7001 	strd	r7, r0, [sp, #4]
    632c:	f10a 0001 	add.w	r0, sl, #1
    6330:	f04f 33ff 	mov.w	r3, #4294967295	@ 0xffffffff
    6334:	46ea      	mov	sl, sp
    6336:	9000      	str	r0, [sp, #0]
    6338:	4630      	mov	r0, r6
    633a:	463a      	mov	r2, r7
    633c:	f001 e908 	blx	7550 <__aeabi_memclr@@Base+0x5a8>
    6340:	2000      	movs	r0, #0
    6342:	463a      	mov	r2, r7
    6344:	55f0      	strb	r0, [r6, r7]
    6346:	f10a 0001 	add.w	r0, sl, #1
    634a:	f89d 1000 	ldrb.w	r1, [sp]
    634e:	07c9      	lsls	r1, r1, #31
    6350:	9902      	ldr	r1, [sp, #8]
    6352:	bf08      	it	eq
    6354:	4601      	moveq	r1, r0
    6356:	6820      	ldr	r0, [r4, #0]
    6358:	6b03      	ldr	r3, [r0, #48]	@ 0x30
    635a:	4620      	mov	r0, r4
    635c:	4798      	blx	r3
    635e:	4606      	mov	r6, r0
    6360:	f89d 0000 	ldrb.w	r0, [sp]
    6364:	07c0      	lsls	r0, r0, #31
    6366:	d002      	beq.n	636e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x182>
    6368:	9802      	ldr	r0, [sp, #8]
    636a:	f000 ef12 	blx	7190 <__aeabi_memclr@@Base+0x1e8>
    636e:	42be      	cmp	r6, r7
    6370:	d10f      	bne.n	6392 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1a6>
    6372:	eba9 060b 	sub.w	r6, r9, fp
    6376:	2e01      	cmp	r6, #1
    6378:	db07      	blt.n	638a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x19e>
    637a:	6820      	ldr	r0, [r4, #0]
    637c:	4659      	mov	r1, fp
    637e:	4632      	mov	r2, r6
    6380:	6b03      	ldr	r3, [r0, #48]	@ 0x30
    6382:	4620      	mov	r0, r4
    6384:	4798      	blx	r3
    6386:	42b0      	cmp	r0, r6
    6388:	d103      	bne.n	6392 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1a6>
    638a:	2000      	movs	r0, #0
    638c:	f8c8 000c 	str.w	r0, [r8, #12]
    6390:	e000      	b.n	6394 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1a8>
    6392:	2400      	movs	r4, #0
    6394:	6828      	ldr	r0, [r5, #0]
    6396:	9904      	ldr	r1, [sp, #16]
    6398:	1a40      	subs	r0, r0, r1
    639a:	d103      	bne.n	63a4 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1b8>
    639c:	4620      	mov	r0, r4
    639e:	b005      	add	sp, #20
    63a0:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    63a4:	f000 ee74 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    63a8:	28b2      	cmp	r0, #178	@ 0xb2
    63aa:	0000      	movs	r0, r0
    63ac:	b5f0      	push	{r4, r5, r6, r7, lr}
    63ae:	b081      	sub	sp, #4
    63b0:	4607      	mov	r7, r0
    63b2:	4608      	mov	r0, r1
    63b4:	460c      	mov	r4, r1
    63b6:	f001 e8d4 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    63ba:	4605      	mov	r5, r0
    63bc:	4620      	mov	r0, r4
    63be:	f001 e8d8 	blx	7570 <__aeabi_memclr@@Base+0x5c8>
    63c2:	2800      	cmp	r0, #0
    63c4:	d407      	bmi.n	63d6 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1ea>
    63c6:	4606      	mov	r6, r0
    63c8:	1d39      	adds	r1, r7, #4
    63ca:	4620      	mov	r0, r4
    63cc:	f001 e8d8 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    63d0:	b128      	cbz	r0, 63de <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1f2>
    63d2:	b001      	add	sp, #4
    63d4:	bdf0      	pop	{r4, r5, r6, r7, pc}
    63d6:	f06f 0015 	mvn.w	r0, #21
    63da:	b001      	add	sp, #4
    63dc:	bdf0      	pop	{r4, r5, r6, r7, pc}
    63de:	4620      	mov	r0, r4
    63e0:	f001 e8be 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    63e4:	1b40      	subs	r0, r0, r5
    63e6:	42b0      	cmp	r0, r6
    63e8:	d233      	bcs.n	6452 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x266>
    63ea:	f107 0108 	add.w	r1, r7, #8
    63ee:	4620      	mov	r0, r4
    63f0:	f001 e8ce 	blx	7590 <__aeabi_memclr@@Base+0x5e8>
    63f4:	2800      	cmp	r0, #0
    63f6:	d1ec      	bne.n	63d2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1e6>
    63f8:	4620      	mov	r0, r4
    63fa:	f001 e8b2 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    63fe:	1b40      	subs	r0, r0, r5
    6400:	42b0      	cmp	r0, r6
    6402:	d226      	bcs.n	6452 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x266>
    6404:	f107 010c 	add.w	r1, r7, #12
    6408:	4620      	mov	r0, r4
    640a:	f001 e8ba 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    640e:	2800      	cmp	r0, #0
    6410:	d1df      	bne.n	63d2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1e6>
    6412:	4620      	mov	r0, r4
    6414:	f001 e8a4 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6418:	1b40      	subs	r0, r0, r5
    641a:	42b0      	cmp	r0, r6
    641c:	d219      	bcs.n	6452 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x266>
    641e:	f107 0110 	add.w	r1, r7, #16
    6422:	4620      	mov	r0, r4
    6424:	f001 e8ac 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    6428:	2800      	cmp	r0, #0
    642a:	d1d2      	bne.n	63d2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1e6>
    642c:	4620      	mov	r0, r4
    642e:	f001 e898 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6432:	1b40      	subs	r0, r0, r5
    6434:	42b0      	cmp	r0, r6
    6436:	d20c      	bcs.n	6452 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x266>
    6438:	f107 0114 	add.w	r1, r7, #20
    643c:	4620      	mov	r0, r4
    643e:	f001 e8a8 	blx	7590 <__aeabi_memclr@@Base+0x5e8>
    6442:	2800      	cmp	r0, #0
    6444:	d1c5      	bne.n	63d2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x1e6>
    6446:	4620      	mov	r0, r4
    6448:	f001 e88a 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    644c:	1b40      	subs	r0, r0, r5
    644e:	42b0      	cmp	r0, r6
    6450:	d303      	bcc.n	645a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x26e>
    6452:	1971      	adds	r1, r6, r5
    6454:	4620      	mov	r0, r4
    6456:	f001 e8a4 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    645a:	2000      	movs	r0, #0
    645c:	b001      	add	sp, #4
    645e:	bdf0      	pop	{r4, r5, r6, r7, pc}
    6460:	b570      	push	{r4, r5, r6, lr}
    6462:	4606      	mov	r6, r0
    6464:	4608      	mov	r0, r1
    6466:	460c      	mov	r4, r1
    6468:	f001 e87a 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    646c:	4605      	mov	r5, r0
    646e:	4620      	mov	r0, r4
    6470:	2100      	movs	r1, #0
    6472:	f001 e89e 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6476:	6871      	ldr	r1, [r6, #4]
    6478:	4620      	mov	r0, r4
    647a:	f001 e89a 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    647e:	b100      	cbz	r0, 6482 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x296>
    6480:	bd70      	pop	{r4, r5, r6, pc}
    6482:	f996 1008 	ldrsb.w	r1, [r6, #8]
    6486:	4620      	mov	r0, r4
    6488:	f001 e89a 	blx	75c0 <__aeabi_memclr@@Base+0x618>
    648c:	2800      	cmp	r0, #0
    648e:	d1f7      	bne.n	6480 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x294>
    6490:	68f1      	ldr	r1, [r6, #12]
    6492:	4620      	mov	r0, r4
    6494:	f001 e88c 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6498:	2800      	cmp	r0, #0
    649a:	d1f1      	bne.n	6480 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x294>
    649c:	6931      	ldr	r1, [r6, #16]
    649e:	4620      	mov	r0, r4
    64a0:	f001 e886 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    64a4:	2800      	cmp	r0, #0
    64a6:	d1eb      	bne.n	6480 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x294>
    64a8:	f996 1014 	ldrsb.w	r1, [r6, #20]
    64ac:	4620      	mov	r0, r4
    64ae:	f001 e888 	blx	75c0 <__aeabi_memclr@@Base+0x618>
    64b2:	2800      	cmp	r0, #0
    64b4:	d1e4      	bne.n	6480 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x294>
    64b6:	4620      	mov	r0, r4
    64b8:	f001 e852 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    64bc:	4606      	mov	r6, r0
    64be:	4620      	mov	r0, r4
    64c0:	4629      	mov	r1, r5
    64c2:	f001 e86e 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    64c6:	1b71      	subs	r1, r6, r5
    64c8:	4620      	mov	r0, r4
    64ca:	f001 e872 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    64ce:	4620      	mov	r0, r4
    64d0:	4631      	mov	r1, r6
    64d2:	f001 e866 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    64d6:	2000      	movs	r0, #0
    64d8:	bd70      	pop	{r4, r5, r6, pc}
    64da:	4770      	bx	lr
    64dc:	f000 bda0 	b.w	7020 <__aeabi_memclr@@Base+0x78>
    64e0:	4801      	ldr	r0, [pc, #4]	@ (64e8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x2fc>)
    64e2:	4478      	add	r0, pc
    64e4:	6800      	ldr	r0, [r0, #0]
    64e6:	4770      	bx	lr
    64e8:	2692      	movs	r6, #146	@ 0x92
    64ea:	0000      	movs	r0, r0
    64ec:	e92d 4ff0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, lr}
    64f0:	af03      	add	r7, sp, #12
    64f2:	b083      	sub	sp, #12
    64f4:	4604      	mov	r4, r0
    64f6:	485d      	ldr	r0, [pc, #372]	@ (666c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x480>)
    64f8:	4689      	mov	r9, r1
    64fa:	4478      	add	r0, pc
    64fc:	f8d0 b000 	ldr.w	fp, [r0]
    6500:	f8db 0000 	ldr.w	r0, [fp]
    6504:	9002      	str	r0, [sp, #8]
    6506:	2000      	movs	r0, #0
    6508:	6809      	ldr	r1, [r1, #0]
    650a:	6020      	str	r0, [r4, #0]
    650c:	2900      	cmp	r1, #0
    650e:	f000 80a2 	beq.w	6656 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x46a>
    6512:	6808      	ldr	r0, [r1, #0]
    6514:	6803      	ldr	r3, [r0, #0]
    6516:	4856      	ldr	r0, [pc, #344]	@ (6670 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x484>)
    6518:	4478      	add	r0, pc
    651a:	6802      	ldr	r2, [r0, #0]
    651c:	a801      	add	r0, sp, #4
    651e:	4798      	blx	r3
    6520:	6825      	ldr	r5, [r4, #0]
    6522:	9e01      	ldr	r6, [sp, #4]
    6524:	b176      	cbz	r6, 6544 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x358>
    6526:	ea87 0006 	eor.w	r0, r7, r6
    652a:	2100      	movs	r1, #0
    652c:	ebb1 3f10 	cmp.w	r1, r0, lsr #12
    6530:	d101      	bne.n	6536 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x34a>
    6532:	f001 e84e 	blx	75d0 <__aeabi_memclr@@Base+0x628>
    6536:	6830      	ldr	r0, [r6, #0]
    6538:	4621      	mov	r1, r4
    653a:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    653e:	4430      	add	r0, r6
    6540:	f001 e84e 	blx	75e0 <__aeabi_memclr@@Base+0x638>
    6544:	b135      	cbz	r5, 6554 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x368>
    6546:	6828      	ldr	r0, [r5, #0]
    6548:	4621      	mov	r1, r4
    654a:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    654e:	4428      	add	r0, r5
    6550:	f000 edd6 	blx	7100 <__aeabi_memclr@@Base+0x158>
    6554:	6820      	ldr	r0, [r4, #0]
    6556:	4285      	cmp	r5, r0
    6558:	d001      	beq.n	655e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x372>
    655a:	f000 ee02 	blx	7160 <__aeabi_memclr@@Base+0x1b8>
    655e:	9801      	ldr	r0, [sp, #4]
    6560:	6026      	str	r6, [r4, #0]
    6562:	b138      	cbz	r0, 6574 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x388>
    6564:	6801      	ldr	r1, [r0, #0]
    6566:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    656a:	4408      	add	r0, r1
    656c:	a901      	add	r1, sp, #4
    656e:	f000 edc8 	blx	7100 <__aeabi_memclr@@Base+0x158>
    6572:	6826      	ldr	r6, [r4, #0]
    6574:	2e00      	cmp	r6, #0
    6576:	d16e      	bne.n	6656 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x46a>
    6578:	2040      	movs	r0, #64	@ 0x40
    657a:	f000 efa2 	blx	74c0 <__aeabi_memclr@@Base+0x518>
    657e:	f100 0838 	add.w	r8, r0, #56	@ 0x38
    6582:	4606      	mov	r6, r0
    6584:	4640      	mov	r0, r8
    6586:	f001 e834 	blx	75f0 <__aeabi_memclr@@Base+0x648>
    658a:	483a      	ldr	r0, [pc, #232]	@ (6674 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x488>)
    658c:	4478      	add	r0, pc
    658e:	f8d0 a000 	ldr.w	sl, [r0]
    6592:	4630      	mov	r0, r6
    6594:	f10a 010c 	add.w	r1, sl, #12
    6598:	f001 e832 	blx	7600 <__aeabi_memclr@@Base+0x658>
    659c:	4836      	ldr	r0, [pc, #216]	@ (6678 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x48c>)
    659e:	4478      	add	r0, pc
    65a0:	6800      	ldr	r0, [r0, #0]
    65a2:	f100 0148 	add.w	r1, r0, #72	@ 0x48
    65a6:	300c      	adds	r0, #12
    65a8:	63b1      	str	r1, [r6, #56]	@ 0x38
    65aa:	2101      	movs	r1, #1
    65ac:	e9c6 0100 	strd	r0, r1, [r6]
    65b0:	2030      	movs	r0, #48	@ 0x30
    65b2:	f000 ef86 	blx	74c0 <__aeabi_memclr@@Base+0x518>
    65b6:	4a31      	ldr	r2, [pc, #196]	@ (667c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x490>)
    65b8:	2120      	movs	r1, #32
    65ba:	2500      	movs	r5, #0
    65bc:	447a      	add	r2, pc
    65be:	f102 0310 	add.w	r3, r2, #16
    65c2:	f962 0a01 	vld1.8	{d16-d17}, [r2], r1
    65c6:	2128      	movs	r1, #40	@ 0x28
    65c8:	f963 2acf 	vld1.64	{d18-d19}, [r3]
    65cc:	edd2 4b00 	vldr	d20, [r2]
    65d0:	2231      	movs	r2, #49	@ 0x31
    65d2:	e9c6 2102 	strd	r2, r1, [r6, #8]
    65d6:	f100 0210 	add.w	r2, r0, #16
    65da:	6130      	str	r0, [r6, #16]
    65dc:	f942 2a0f 	vst1.8	{d18-d19}, [r2]
    65e0:	f100 0220 	add.w	r2, r0, #32
    65e4:	f940 0a01 	vst1.8	{d16-d17}, [r0], r1
    65e8:	f10a 0118 	add.w	r1, sl, #24
    65ec:	7005      	strb	r5, [r0, #0]
    65ee:	f106 0014 	add.w	r0, r6, #20
    65f2:	f942 470f 	vst1.8	{d20}, [r2]
    65f6:	464a      	mov	r2, r9
    65f8:	f001 e80a 	blx	7610 <__aeabi_memclr@@Base+0x668>
    65fc:	4820      	ldr	r0, [pc, #128]	@ (6680 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x494>)
    65fe:	4478      	add	r0, pc
    6600:	6800      	ldr	r0, [r0, #0]
    6602:	f100 020c 	add.w	r2, r0, #12
    6606:	f100 0168 	add.w	r1, r0, #104	@ 0x68
    660a:	3038      	adds	r0, #56	@ 0x38
    660c:	6032      	str	r2, [r6, #0]
    660e:	f04f 32ff 	mov.w	r2, #4294967295	@ 0xffffffff
    6612:	6170      	str	r0, [r6, #20]
    6614:	f243 102d 	movw	r0, #12589	@ 0x312d
    6618:	6272      	str	r2, [r6, #36]	@ 0x24
    661a:	e9c6 550b 	strd	r5, r5, [r6, #44]	@ 0x2c
    661e:	e9c6 510d 	strd	r5, r1, [r6, #52]	@ 0x34
    6622:	f8a6 0029 	strh.w	r0, [r6, #41]	@ 0x29
    6626:	2004      	movs	r0, #4
    6628:	f886 502b 	strb.w	r5, [r6, #43]	@ 0x2b
    662c:	4621      	mov	r1, r4
    662e:	f886 0028 	strb.w	r0, [r6, #40]	@ 0x28
    6632:	4640      	mov	r0, r8
    6634:	6825      	ldr	r5, [r4, #0]
    6636:	f000 efd4 	blx	75e0 <__aeabi_memclr@@Base+0x638>
    663a:	b135      	cbz	r5, 664a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x45e>
    663c:	6828      	ldr	r0, [r5, #0]
    663e:	4621      	mov	r1, r4
    6640:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    6644:	4428      	add	r0, r5
    6646:	f000 ed5c 	blx	7100 <__aeabi_memclr@@Base+0x158>
    664a:	6820      	ldr	r0, [r4, #0]
    664c:	4285      	cmp	r5, r0
    664e:	d001      	beq.n	6654 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x468>
    6650:	f000 ed86 	blx	7160 <__aeabi_memclr@@Base+0x1b8>
    6654:	6026      	str	r6, [r4, #0]
    6656:	f8db 0000 	ldr.w	r0, [fp]
    665a:	9902      	ldr	r1, [sp, #8]
    665c:	1a40      	subs	r0, r0, r1
    665e:	d102      	bne.n	6666 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x47a>
    6660:	b003      	add	sp, #12
    6662:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    6666:	f000 ed14 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    666a:	bf00      	nop
    666c:	2676      	movs	r6, #118	@ 0x76
    666e:	0000      	movs	r0, r0
    6670:	265c      	movs	r6, #92	@ 0x5c
    6672:	0000      	movs	r0, r0
    6674:	2600      	movs	r6, #0
    6676:	0000      	movs	r0, r0
    6678:	25f2      	movs	r5, #242	@ 0xf2
    667a:	0000      	movs	r0, r0
    667c:	cec8      	ldmia	r6, {r3, r6, r7}
    667e:	ffff 2596 	vsli.64	d18, d6, #63	@ 0x3f
    6682:	0000      	movs	r0, r0
    6684:	b510      	push	{r4, lr}
    6686:	4604      	mov	r4, r0
    6688:	6800      	ldr	r0, [r0, #0]
    668a:	2100      	movs	r1, #0
    668c:	6021      	str	r1, [r4, #0]
    668e:	b110      	cbz	r0, 6696 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x4aa>
    6690:	6801      	ldr	r1, [r0, #0]
    6692:	6849      	ldr	r1, [r1, #4]
    6694:	4788      	blx	r1
    6696:	4620      	mov	r0, r4
    6698:	bd10      	pop	{r4, pc}
    669a:	defe      	udf	#254	@ 0xfe
    669c:	e92d 47f0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, lr}
    66a0:	ed2d 8b04 	vpush	{d8-d9}
    66a4:	b0a6      	sub	sp, #152	@ 0x98
    66a6:	4604      	mov	r4, r0
    66a8:	484b      	ldr	r0, [pc, #300]	@ (67d8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x5ec>)
    66aa:	ef80 8050 	vmov.i32	q4, #0	@ 0x00000000
    66ae:	252c      	movs	r5, #44	@ 0x2c
    66b0:	4698      	mov	r8, r3
    66b2:	4691      	mov	r9, r2
    66b4:	460e      	mov	r6, r1
    66b6:	4478      	add	r0, pc
    66b8:	f8d0 a000 	ldr.w	sl, [r0]
    66bc:	f8da 0000 	ldr.w	r0, [sl]
    66c0:	9025      	str	r0, [sp, #148]	@ 0x94
    66c2:	af16      	add	r7, sp, #88	@ 0x58
    66c4:	f107 0020 	add.w	r0, r7, #32
    66c8:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    66cc:	f107 0010 	add.w	r0, r7, #16
    66d0:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    66d4:	4638      	mov	r0, r7
    66d6:	f900 8ac5 	vst1.64	{d8-d9}, [r0], r5
    66da:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    66de:	4638      	mov	r0, r7
    66e0:	f000 ef9e 	blx	7620 <__aeabi_memclr@@Base+0x678>
    66e4:	a806      	add	r0, sp, #24
    66e6:	f100 0120 	add.w	r1, r0, #32
    66ea:	f901 8acf 	vst1.64	{d8-d9}, [r1]
    66ee:	f100 0110 	add.w	r1, r0, #16
    66f2:	f901 8acf 	vst1.64	{d8-d9}, [r1]
    66f6:	4601      	mov	r1, r0
    66f8:	f901 8ac5 	vst1.64	{d8-d9}, [r1], r5
    66fc:	f901 8a8f 	vst1.32	{d8-d9}, [r1]
    6700:	f000 ef8e 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6704:	2000      	movs	r0, #0
    6706:	e9cd 0002 	strd	r0, r0, [sp, #8]
    670a:	9004      	str	r0, [sp, #16]
    670c:	a802      	add	r0, sp, #8
    670e:	f100 0508 	add.w	r5, r0, #8
    6712:	4628      	mov	r0, r5
    6714:	f000 ef8c 	blx	7630 <__aeabi_memclr@@Base+0x688>
    6718:	6830      	ldr	r0, [r6, #0]
    671a:	68c1      	ldr	r1, [r0, #12]
    671c:	4630      	mov	r0, r6
    671e:	4788      	blx	r1
    6720:	4601      	mov	r1, r0
    6722:	4638      	mov	r0, r7
    6724:	f000 ef8c 	blx	7640 <__aeabi_memclr@@Base+0x698>
    6728:	4601      	mov	r1, r0
    672a:	b958      	cbnz	r0, 6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    672c:	a816      	add	r0, sp, #88	@ 0x58
    672e:	4649      	mov	r1, r9
    6730:	f000 ef3e 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6734:	4601      	mov	r1, r0
    6736:	b928      	cbnz	r0, 6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    6738:	a816      	add	r0, sp, #88	@ 0x58
    673a:	4641      	mov	r1, r8
    673c:	f000 ef88 	blx	7650 <__aeabi_memclr@@Base+0x6a8>
    6740:	4601      	mov	r1, r0
    6742:	b1f0      	cbz	r0, 6782 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x596>
    6744:	a802      	add	r0, sp, #8
    6746:	f000 ef8c 	blx	7660 <__aeabi_memclr@@Base+0x6b8>
    674a:	9802      	ldr	r0, [sp, #8]
    674c:	9903      	ldr	r1, [sp, #12]
    674e:	6020      	str	r0, [r4, #0]
    6750:	6061      	str	r1, [r4, #4]
    6752:	f104 0008 	add.w	r0, r4, #8
    6756:	4629      	mov	r1, r5
    6758:	f000 ef8a 	blx	7670 <__aeabi_memclr@@Base+0x6c8>
    675c:	4628      	mov	r0, r5
    675e:	f000 ece8 	blx	7130 <__aeabi_memclr@@Base+0x188>
    6762:	a806      	add	r0, sp, #24
    6764:	f000 ef8c 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    6768:	a816      	add	r0, sp, #88	@ 0x58
    676a:	f000 ef8a 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    676e:	f8da 0000 	ldr.w	r0, [sl]
    6772:	9925      	ldr	r1, [sp, #148]	@ 0x94
    6774:	1a40      	subs	r0, r0, r1
    6776:	d12c      	bne.n	67d2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x5e6>
    6778:	b026      	add	sp, #152	@ 0x98
    677a:	ecbd 8b04 	vpop	{d8-d9}
    677e:	e8bd 87f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, pc}
    6782:	69b0      	ldr	r0, [r6, #24]
    6784:	6801      	ldr	r1, [r0, #0]
    6786:	694f      	ldr	r7, [r1, #20]
    6788:	2100      	movs	r1, #0
    678a:	9100      	str	r1, [sp, #0]
    678c:	aa16      	add	r2, sp, #88	@ 0x58
    678e:	ab06      	add	r3, sp, #24
    6790:	2101      	movs	r1, #1
    6792:	47b8      	blx	r7
    6794:	b150      	cbz	r0, 67ac <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x5c0>
    6796:	4601      	mov	r1, r0
    6798:	304a      	adds	r0, #74	@ 0x4a
    679a:	d1d3      	bne.n	6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    679c:	480f      	ldr	r0, [pc, #60]	@ (67dc <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x5f0>)
    679e:	4478      	add	r0, pc
    67a0:	6800      	ldr	r0, [r0, #0]
    67a2:	6801      	ldr	r1, [r0, #0]
    67a4:	b971      	cbnz	r1, 67c4 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x5d8>
    67a6:	f06f 0149 	mvn.w	r1, #73	@ 0x49
    67aa:	e7cb      	b.n	6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    67ac:	a802      	add	r0, sp, #8
    67ae:	a906      	add	r1, sp, #24
    67b0:	f000 ef6e 	blx	7690 <__aeabi_memclr@@Base+0x6e8>
    67b4:	4601      	mov	r1, r0
    67b6:	2800      	cmp	r0, #0
    67b8:	d1c4      	bne.n	6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    67ba:	9802      	ldr	r0, [sp, #8]
    67bc:	2800      	cmp	r0, #0
    67be:	d1c4      	bne.n	674a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x55e>
    67c0:	2100      	movs	r1, #0
    67c2:	e7bf      	b.n	6744 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x558>
    67c4:	6808      	ldr	r0, [r1, #0]
    67c6:	464a      	mov	r2, r9
    67c8:	4643      	mov	r3, r8
    67ca:	6907      	ldr	r7, [r0, #16]
    67cc:	4620      	mov	r0, r4
    67ce:	47b8      	blx	r7
    67d0:	e7c4      	b.n	675c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x570>
    67d2:	f000 ec5e 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    67d6:	bf00      	nop
    67d8:	24ba      	movs	r4, #186	@ 0xba
    67da:	0000      	movs	r0, r0
    67dc:	23fa      	movs	r3, #250	@ 0xfa
    67de:	0000      	movs	r0, r0
    67e0:	e92d 47f0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, lr}
    67e4:	ed2d 8b04 	vpush	{d8-d9}
    67e8:	b0a6      	sub	sp, #152	@ 0x98
    67ea:	4682      	mov	sl, r0
    67ec:	4848      	ldr	r0, [pc, #288]	@ (6910 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x724>)
    67ee:	ef80 8050 	vmov.i32	q4, #0	@ 0x00000000
    67f2:	242c      	movs	r4, #44	@ 0x2c
    67f4:	4690      	mov	r8, r2
    67f6:	460f      	mov	r7, r1
    67f8:	4478      	add	r0, pc
    67fa:	f8d0 9000 	ldr.w	r9, [r0]
    67fe:	f8d9 0000 	ldr.w	r0, [r9]
    6802:	9025      	str	r0, [sp, #148]	@ 0x94
    6804:	ae16      	add	r6, sp, #88	@ 0x58
    6806:	f106 0020 	add.w	r0, r6, #32
    680a:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    680e:	f106 0010 	add.w	r0, r6, #16
    6812:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6816:	4630      	mov	r0, r6
    6818:	f900 8ac4 	vst1.64	{d8-d9}, [r0], r4
    681c:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    6820:	4630      	mov	r0, r6
    6822:	f000 eefe 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6826:	a806      	add	r0, sp, #24
    6828:	f100 0120 	add.w	r1, r0, #32
    682c:	f901 8acf 	vst1.64	{d8-d9}, [r1]
    6830:	f100 0110 	add.w	r1, r0, #16
    6834:	f901 8acf 	vst1.64	{d8-d9}, [r1]
    6838:	4601      	mov	r1, r0
    683a:	f901 8ac4 	vst1.64	{d8-d9}, [r1], r4
    683e:	f901 8a8f 	vst1.32	{d8-d9}, [r1]
    6842:	f000 eeee 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6846:	2400      	movs	r4, #0
    6848:	e9cd 4402 	strd	r4, r4, [sp, #8]
    684c:	9404      	str	r4, [sp, #16]
    684e:	a802      	add	r0, sp, #8
    6850:	f100 0508 	add.w	r5, r0, #8
    6854:	4628      	mov	r0, r5
    6856:	f000 eeec 	blx	7630 <__aeabi_memclr@@Base+0x688>
    685a:	6838      	ldr	r0, [r7, #0]
    685c:	68c1      	ldr	r1, [r0, #12]
    685e:	4638      	mov	r0, r7
    6860:	4788      	blx	r1
    6862:	4601      	mov	r1, r0
    6864:	4630      	mov	r0, r6
    6866:	f000 eeec 	blx	7640 <__aeabi_memclr@@Base+0x698>
    686a:	4601      	mov	r1, r0
    686c:	b300      	cbz	r0, 68b0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x6c4>
    686e:	a802      	add	r0, sp, #8
    6870:	f000 eef6 	blx	7660 <__aeabi_memclr@@Base+0x6b8>
    6874:	9802      	ldr	r0, [sp, #8]
    6876:	9903      	ldr	r1, [sp, #12]
    6878:	f8ca 0000 	str.w	r0, [sl]
    687c:	f8ca 1004 	str.w	r1, [sl, #4]
    6880:	f10a 0008 	add.w	r0, sl, #8
    6884:	4629      	mov	r1, r5
    6886:	f000 eef4 	blx	7670 <__aeabi_memclr@@Base+0x6c8>
    688a:	4628      	mov	r0, r5
    688c:	f000 ec50 	blx	7130 <__aeabi_memclr@@Base+0x188>
    6890:	a806      	add	r0, sp, #24
    6892:	f000 eef6 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    6896:	a816      	add	r0, sp, #88	@ 0x58
    6898:	f000 eef2 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    689c:	f8d9 0000 	ldr.w	r0, [r9]
    68a0:	9925      	ldr	r1, [sp, #148]	@ 0x94
    68a2:	1a40      	subs	r0, r0, r1
    68a4:	d132      	bne.n	690c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x720>
    68a6:	b026      	add	sp, #152	@ 0x98
    68a8:	ecbd 8b04 	vpop	{d8-d9}
    68ac:	e8bd 87f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, pc}
    68b0:	69b8      	ldr	r0, [r7, #24]
    68b2:	6801      	ldr	r1, [r0, #0]
    68b4:	694f      	ldr	r7, [r1, #20]
    68b6:	9400      	str	r4, [sp, #0]
    68b8:	aa16      	add	r2, sp, #88	@ 0x58
    68ba:	ab06      	add	r3, sp, #24
    68bc:	2102      	movs	r1, #2
    68be:	47b8      	blx	r7
    68c0:	b150      	cbz	r0, 68d8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x6ec>
    68c2:	4601      	mov	r1, r0
    68c4:	304a      	adds	r0, #74	@ 0x4a
    68c6:	d1d2      	bne.n	686e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x682>
    68c8:	4812      	ldr	r0, [pc, #72]	@ (6914 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x728>)
    68ca:	4478      	add	r0, pc
    68cc:	6800      	ldr	r0, [r0, #0]
    68ce:	6801      	ldr	r1, [r0, #0]
    68d0:	b9b1      	cbnz	r1, 6900 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x714>
    68d2:	f06f 0149 	mvn.w	r1, #73	@ 0x49
    68d6:	e7ca      	b.n	686e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x682>
    68d8:	a802      	add	r0, sp, #8
    68da:	a906      	add	r1, sp, #24
    68dc:	f000 eed8 	blx	7690 <__aeabi_memclr@@Base+0x6e8>
    68e0:	4601      	mov	r1, r0
    68e2:	2800      	cmp	r0, #0
    68e4:	d1c3      	bne.n	686e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x682>
    68e6:	9802      	ldr	r0, [sp, #8]
    68e8:	2800      	cmp	r0, #0
    68ea:	d1c3      	bne.n	6874 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x688>
    68ec:	480a      	ldr	r0, [pc, #40]	@ (6918 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x72c>)
    68ee:	4641      	mov	r1, r8
    68f0:	2300      	movs	r3, #0
    68f2:	4478      	add	r0, pc
    68f4:	6802      	ldr	r2, [r0, #0]
    68f6:	a806      	add	r0, sp, #24
    68f8:	f000 f9c8 	bl	6c8c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xaa0>
    68fc:	4601      	mov	r1, r0
    68fe:	e7b6      	b.n	686e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x682>
    6900:	6808      	ldr	r0, [r1, #0]
    6902:	4642      	mov	r2, r8
    6904:	6943      	ldr	r3, [r0, #20]
    6906:	4650      	mov	r0, sl
    6908:	4798      	blx	r3
    690a:	e7be      	b.n	688a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x69e>
    690c:	f000 ebc0 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    6910:	2378      	movs	r3, #120	@ 0x78
    6912:	0000      	movs	r0, r0
    6914:	22ce      	movs	r2, #206	@ 0xce
    6916:	0000      	movs	r0, r0
    6918:	22aa      	movs	r2, #170	@ 0xaa
    691a:	0000      	movs	r0, r0
    691c:	e92d 43f0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, lr}
    6920:	b081      	sub	sp, #4
    6922:	ed2d 8b04 	vpush	{d8-d9}
    6926:	b0a6      	sub	sp, #152	@ 0x98
    6928:	4604      	mov	r4, r0
    692a:	4837      	ldr	r0, [pc, #220]	@ (6a08 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x81c>)
    692c:	4478      	add	r0, pc
    692e:	6807      	ldr	r7, [r0, #0]
    6930:	6838      	ldr	r0, [r7, #0]
    6932:	9025      	str	r0, [sp, #148]	@ 0x94
    6934:	6a60      	ldr	r0, [r4, #36]	@ 0x24
    6936:	1c41      	adds	r1, r0, #1
    6938:	d15a      	bne.n	69f0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x804>
    693a:	f10d 0958 	add.w	r9, sp, #88	@ 0x58
    693e:	ef80 8050 	vmov.i32	q4, #0	@ 0x00000000
    6942:	f04f 082c 	mov.w	r8, #44	@ 0x2c
    6946:	4648      	mov	r0, r9
    6948:	f900 8ac8 	vst1.64	{d8-d9}, [r0], r8
    694c:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    6950:	f109 0020 	add.w	r0, r9, #32
    6954:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6958:	f109 0010 	add.w	r0, r9, #16
    695c:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6960:	4648      	mov	r0, r9
    6962:	f000 ee5e 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6966:	ae06      	add	r6, sp, #24
    6968:	f106 0020 	add.w	r0, r6, #32
    696c:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6970:	f106 0010 	add.w	r0, r6, #16
    6974:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6978:	4630      	mov	r0, r6
    697a:	f900 8ac8 	vst1.64	{d8-d9}, [r0], r8
    697e:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    6982:	4630      	mov	r0, r6
    6984:	f000 ee4c 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6988:	6820      	ldr	r0, [r4, #0]
    698a:	68c1      	ldr	r1, [r0, #12]
    698c:	4620      	mov	r0, r4
    698e:	4788      	blx	r1
    6990:	4601      	mov	r1, r0
    6992:	4648      	mov	r0, r9
    6994:	f000 ee54 	blx	7640 <__aeabi_memclr@@Base+0x698>
    6998:	69a0      	ldr	r0, [r4, #24]
    699a:	f04f 0800 	mov.w	r8, #0
    699e:	464a      	mov	r2, r9
    69a0:	4633      	mov	r3, r6
    69a2:	6801      	ldr	r1, [r0, #0]
    69a4:	694d      	ldr	r5, [r1, #20]
    69a6:	f06f 417f 	mvn.w	r1, #4278190080	@ 0xff000000
    69aa:	f8cd 8000 	str.w	r8, [sp]
    69ae:	47a8      	blx	r5
    69b0:	b9b8      	cbnz	r0, 69e2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x7f6>
    69b2:	e9cd 8802 	strd	r8, r8, [sp, #8]
    69b6:	f8cd 8010 	str.w	r8, [sp, #16]
    69ba:	ae02      	add	r6, sp, #8
    69bc:	f106 0508 	add.w	r5, r6, #8
    69c0:	4628      	mov	r0, r5
    69c2:	f000 ee36 	blx	7630 <__aeabi_memclr@@Base+0x688>
    69c6:	a906      	add	r1, sp, #24
    69c8:	4630      	mov	r0, r6
    69ca:	f000 ee62 	blx	7690 <__aeabi_memclr@@Base+0x6e8>
    69ce:	9902      	ldr	r1, [sp, #8]
    69d0:	4308      	orrs	r0, r1
    69d2:	d103      	bne.n	69dc <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x7f0>
    69d4:	a806      	add	r0, sp, #24
    69d6:	f000 edcc 	blx	7570 <__aeabi_memclr@@Base+0x5c8>
    69da:	6260      	str	r0, [r4, #36]	@ 0x24
    69dc:	4628      	mov	r0, r5
    69de:	f000 eba8 	blx	7130 <__aeabi_memclr@@Base+0x188>
    69e2:	a806      	add	r0, sp, #24
    69e4:	f000 ee4c 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    69e8:	a816      	add	r0, sp, #88	@ 0x58
    69ea:	f000 ee4a 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    69ee:	6a60      	ldr	r0, [r4, #36]	@ 0x24
    69f0:	6839      	ldr	r1, [r7, #0]
    69f2:	9a25      	ldr	r2, [sp, #148]	@ 0x94
    69f4:	1a89      	subs	r1, r1, r2
    69f6:	d105      	bne.n	6a04 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x818>
    69f8:	b026      	add	sp, #152	@ 0x98
    69fa:	ecbd 8b04 	vpop	{d8-d9}
    69fe:	b001      	add	sp, #4
    6a00:	e8bd 83f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, pc}
    6a04:	f000 eb44 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    6a08:	2244      	movs	r2, #68	@ 0x44
    6a0a:	0000      	movs	r0, r0
    6a0c:	e92d 4ff0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, lr}
    6a10:	b081      	sub	sp, #4
    6a12:	ed2d 8b04 	vpush	{d8-d9}
    6a16:	b0a6      	sub	sp, #152	@ 0x98
    6a18:	4682      	mov	sl, r0
    6a1a:	4847      	ldr	r0, [pc, #284]	@ (6b38 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x94c>)
    6a1c:	f101 0534 	add.w	r5, r1, #52	@ 0x34
    6a20:	460f      	mov	r7, r1
    6a22:	4478      	add	r0, pc
    6a24:	6804      	ldr	r4, [r0, #0]
    6a26:	6820      	ldr	r0, [r4, #0]
    6a28:	9025      	str	r0, [sp, #148]	@ 0x94
    6a2a:	4628      	mov	r0, r5
    6a2c:	f000 ee38 	blx	76a0 <__aeabi_memclr@@Base+0x6f8>
    6a30:	463e      	mov	r6, r7
    6a32:	f816 0f28 	ldrb.w	r0, [r6, #40]!
    6a36:	6871      	ldr	r1, [r6, #4]
    6a38:	07c2      	lsls	r2, r0, #31
    6a3a:	bf08      	it	eq
    6a3c:	0841      	lsreq	r1, r0, #1
    6a3e:	2902      	cmp	r1, #2
    6a40:	d167      	bne.n	6b12 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x926>
    6a42:	2002      	movs	r0, #2
    6a44:	2100      	movs	r1, #0
    6a46:	f04f 32ff 	mov.w	r2, #4294967295	@ 0xffffffff
    6a4a:	9000      	str	r0, [sp, #0]
    6a4c:	4630      	mov	r0, r6
    6a4e:	4b3b      	ldr	r3, [pc, #236]	@ (6b3c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x950>)
    6a50:	447b      	add	r3, pc
    6a52:	f000 ee2e 	blx	76b0 <__aeabi_memclr@@Base+0x708>
    6a56:	2800      	cmp	r0, #0
    6a58:	d15b      	bne.n	6b12 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x926>
    6a5a:	f10d 0858 	add.w	r8, sp, #88	@ 0x58
    6a5e:	ef80 8050 	vmov.i32	q4, #0	@ 0x00000000
    6a62:	f04f 0b2c 	mov.w	fp, #44	@ 0x2c
    6a66:	4640      	mov	r0, r8
    6a68:	f900 8acb 	vst1.64	{d8-d9}, [r0], fp
    6a6c:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    6a70:	f108 0020 	add.w	r0, r8, #32
    6a74:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6a78:	f108 0010 	add.w	r0, r8, #16
    6a7c:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6a80:	4640      	mov	r0, r8
    6a82:	f000 edce 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6a86:	f10d 0918 	add.w	r9, sp, #24
    6a8a:	f109 0020 	add.w	r0, r9, #32
    6a8e:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6a92:	f109 0010 	add.w	r0, r9, #16
    6a96:	f900 8acf 	vst1.64	{d8-d9}, [r0]
    6a9a:	4648      	mov	r0, r9
    6a9c:	f900 8acb 	vst1.64	{d8-d9}, [r0], fp
    6aa0:	f900 8a8f 	vst1.32	{d8-d9}, [r0]
    6aa4:	4648      	mov	r0, r9
    6aa6:	f000 edbc 	blx	7620 <__aeabi_memclr@@Base+0x678>
    6aaa:	6838      	ldr	r0, [r7, #0]
    6aac:	68c1      	ldr	r1, [r0, #12]
    6aae:	4638      	mov	r0, r7
    6ab0:	4788      	blx	r1
    6ab2:	4601      	mov	r1, r0
    6ab4:	4640      	mov	r0, r8
    6ab6:	f000 edc4 	blx	7640 <__aeabi_memclr@@Base+0x698>
    6aba:	69b8      	ldr	r0, [r7, #24]
    6abc:	4642      	mov	r2, r8
    6abe:	464b      	mov	r3, r9
    6ac0:	6801      	ldr	r1, [r0, #0]
    6ac2:	694f      	ldr	r7, [r1, #20]
    6ac4:	2100      	movs	r1, #0
    6ac6:	9100      	str	r1, [sp, #0]
    6ac8:	f64f 71fe 	movw	r1, #65534	@ 0xfffe
    6acc:	f2c0 01ff 	movt	r1, #255	@ 0xff
    6ad0:	47b8      	blx	r7
    6ad2:	b9c0      	cbnz	r0, 6b06 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x91a>
    6ad4:	f10d 0808 	add.w	r8, sp, #8
    6ad8:	2000      	movs	r0, #0
    6ada:	f108 0708 	add.w	r7, r8, #8
    6ade:	e9cd 0002 	strd	r0, r0, [sp, #8]
    6ae2:	9004      	str	r0, [sp, #16]
    6ae4:	4638      	mov	r0, r7
    6ae6:	f000 eda4 	blx	7630 <__aeabi_memclr@@Base+0x688>
    6aea:	a906      	add	r1, sp, #24
    6aec:	4640      	mov	r0, r8
    6aee:	f000 edd0 	blx	7690 <__aeabi_memclr@@Base+0x6e8>
    6af2:	9902      	ldr	r1, [sp, #8]
    6af4:	4308      	orrs	r0, r1
    6af6:	d103      	bne.n	6b00 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x914>
    6af8:	a806      	add	r0, sp, #24
    6afa:	4631      	mov	r1, r6
    6afc:	f000 ede0 	blx	76c0 <__aeabi_memclr@@Base+0x718>
    6b00:	4638      	mov	r0, r7
    6b02:	f000 eb16 	blx	7130 <__aeabi_memclr@@Base+0x188>
    6b06:	a806      	add	r0, sp, #24
    6b08:	f000 edba 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    6b0c:	a816      	add	r0, sp, #88	@ 0x58
    6b0e:	f000 edb8 	blx	7680 <__aeabi_memclr@@Base+0x6d8>
    6b12:	4650      	mov	r0, sl
    6b14:	4631      	mov	r1, r6
    6b16:	f000 eddc 	blx	76d0 <__aeabi_memclr@@Base+0x728>
    6b1a:	4628      	mov	r0, r5
    6b1c:	f000 ede0 	blx	76e0 <__aeabi_memclr@@Base+0x738>
    6b20:	6820      	ldr	r0, [r4, #0]
    6b22:	9925      	ldr	r1, [sp, #148]	@ 0x94
    6b24:	1a40      	subs	r0, r0, r1
    6b26:	d105      	bne.n	6b34 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x948>
    6b28:	b026      	add	sp, #152	@ 0x98
    6b2a:	ecbd 8b04 	vpop	{d8-d9}
    6b2e:	b001      	add	sp, #4
    6b30:	e8bd 8ff0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, fp, pc}
    6b34:	f000 eaac 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    6b38:	214e      	movs	r1, #78	@ 0x4e
    6b3a:	0000      	movs	r0, r0
    6b3c:	c3c8      	stmia	r3!, {r3, r6, r7}
    6b3e:	ffff 6980 	vtbl.8	d22, {d31-<overflow reg d32}, d0
    6b42:	4770      	bx	lr
    6b44:	b510      	push	{r4, lr}
    6b46:	4604      	mov	r4, r0
    6b48:	4805      	ldr	r0, [pc, #20]	@ (6b60 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x974>)
    6b4a:	4478      	add	r0, pc
    6b4c:	6801      	ldr	r1, [r0, #0]
    6b4e:	4620      	mov	r0, r4
    6b50:	f000 f86c 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6b54:	f104 0038 	add.w	r0, r4, #56	@ 0x38
    6b58:	f000 edca 	blx	76f0 <__aeabi_memclr@@Base+0x748>
    6b5c:	4620      	mov	r0, r4
    6b5e:	bd10      	pop	{r4, pc}
    6b60:	2042      	movs	r0, #66	@ 0x42
    6b62:	0000      	movs	r0, r0
    6b64:	b510      	push	{r4, lr}
    6b66:	4604      	mov	r4, r0
    6b68:	4807      	ldr	r0, [pc, #28]	@ (6b88 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x99c>)
    6b6a:	4478      	add	r0, pc
    6b6c:	6801      	ldr	r1, [r0, #0]
    6b6e:	4620      	mov	r0, r4
    6b70:	f000 f85c 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6b74:	f104 0038 	add.w	r0, r4, #56	@ 0x38
    6b78:	f000 edba 	blx	76f0 <__aeabi_memclr@@Base+0x748>
    6b7c:	4620      	mov	r0, r4
    6b7e:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    6b82:	f000 ba4d 	b.w	7020 <__aeabi_memclr@@Base+0x78>
    6b86:	bf00      	nop
    6b88:	2022      	movs	r0, #34	@ 0x22
    6b8a:	0000      	movs	r0, r0
    6b8c:	b510      	push	{r4, lr}
    6b8e:	4604      	mov	r4, r0
    6b90:	4806      	ldr	r0, [pc, #24]	@ (6bac <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x9c0>)
    6b92:	4478      	add	r0, pc
    6b94:	6801      	ldr	r1, [r0, #0]
    6b96:	f1a4 0014 	sub.w	r0, r4, #20
    6b9a:	f000 f847 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6b9e:	f104 0024 	add.w	r0, r4, #36	@ 0x24
    6ba2:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    6ba6:	f000 ba41 	b.w	702c <__aeabi_memclr@@Base+0x84>
    6baa:	bf00      	nop
    6bac:	1ffa      	subs	r2, r7, #7
    6bae:	0000      	movs	r0, r0
    6bb0:	b5b0      	push	{r4, r5, r7, lr}
    6bb2:	4604      	mov	r4, r0
    6bb4:	4808      	ldr	r0, [pc, #32]	@ (6bd8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x9ec>)
    6bb6:	f1a4 0514 	sub.w	r5, r4, #20
    6bba:	4478      	add	r0, pc
    6bbc:	6801      	ldr	r1, [r0, #0]
    6bbe:	4628      	mov	r0, r5
    6bc0:	f000 f834 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6bc4:	f104 0024 	add.w	r0, r4, #36	@ 0x24
    6bc8:	f000 ed92 	blx	76f0 <__aeabi_memclr@@Base+0x748>
    6bcc:	4628      	mov	r0, r5
    6bce:	e8bd 40b0 	ldmia.w	sp!, {r4, r5, r7, lr}
    6bd2:	f000 ba25 	b.w	7020 <__aeabi_memclr@@Base+0x78>
    6bd6:	bf00      	nop
    6bd8:	1fd2      	subs	r2, r2, #7
    6bda:	0000      	movs	r0, r0
    6bdc:	b580      	push	{r7, lr}
    6bde:	6801      	ldr	r1, [r0, #0]
    6be0:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    6be4:	4408      	add	r0, r1
    6be6:	4905      	ldr	r1, [pc, #20]	@ (6bfc <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa10>)
    6be8:	4479      	add	r1, pc
    6bea:	6809      	ldr	r1, [r1, #0]
    6bec:	f000 f81e 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6bf0:	3038      	adds	r0, #56	@ 0x38
    6bf2:	e8bd 4080 	ldmia.w	sp!, {r7, lr}
    6bf6:	f000 ba19 	b.w	702c <__aeabi_memclr@@Base+0x84>
    6bfa:	bf00      	nop
    6bfc:	1fa4      	subs	r4, r4, #6
    6bfe:	0000      	movs	r0, r0
    6c00:	b510      	push	{r4, lr}
    6c02:	6801      	ldr	r1, [r0, #0]
    6c04:	f851 1c0c 	ldr.w	r1, [r1, #-12]
    6c08:	1844      	adds	r4, r0, r1
    6c0a:	4807      	ldr	r0, [pc, #28]	@ (6c28 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa3c>)
    6c0c:	4478      	add	r0, pc
    6c0e:	6801      	ldr	r1, [r0, #0]
    6c10:	4620      	mov	r0, r4
    6c12:	f000 f80b 	bl	6c2c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa40>
    6c16:	f104 0038 	add.w	r0, r4, #56	@ 0x38
    6c1a:	f000 ed6a 	blx	76f0 <__aeabi_memclr@@Base+0x748>
    6c1e:	4620      	mov	r0, r4
    6c20:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    6c24:	f000 b9fc 	b.w	7020 <__aeabi_memclr@@Base+0x78>
    6c28:	1f80      	subs	r0, r0, #6
    6c2a:	0000      	movs	r0, r0
    6c2c:	b570      	push	{r4, r5, r6, lr}
    6c2e:	4604      	mov	r4, r0
    6c30:	6808      	ldr	r0, [r1, #0]
    6c32:	460d      	mov	r5, r1
    6c34:	4626      	mov	r6, r4
    6c36:	6020      	str	r0, [r4, #0]
    6c38:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    6c3c:	6a89      	ldr	r1, [r1, #40]	@ 0x28
    6c3e:	5021      	str	r1, [r4, r0]
    6c40:	6ae8      	ldr	r0, [r5, #44]	@ 0x2c
    6c42:	f846 0f14 	str.w	r0, [r6, #20]!
    6c46:	f106 0020 	add.w	r0, r6, #32
    6c4a:	f000 ed5a 	blx	7700 <__aeabi_memclr@@Base+0x758>
    6c4e:	7d30      	ldrb	r0, [r6, #20]
    6c50:	07c0      	lsls	r0, r0, #31
    6c52:	d002      	beq.n	6c5a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa6e>
    6c54:	6b20      	ldr	r0, [r4, #48]	@ 0x30
    6c56:	f000 ea9c 	blx	7190 <__aeabi_memclr@@Base+0x1e8>
    6c5a:	f105 0118 	add.w	r1, r5, #24
    6c5e:	4630      	mov	r0, r6
    6c60:	f000 ed56 	blx	7710 <__aeabi_memclr@@Base+0x768>
    6c64:	68a8      	ldr	r0, [r5, #8]
    6c66:	6020      	str	r0, [r4, #0]
    6c68:	f850 0c0c 	ldr.w	r0, [r0, #-12]
    6c6c:	6969      	ldr	r1, [r5, #20]
    6c6e:	5021      	str	r1, [r4, r0]
    6c70:	7a20      	ldrb	r0, [r4, #8]
    6c72:	07c0      	lsls	r0, r0, #31
    6c74:	d002      	beq.n	6c7c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa90>
    6c76:	6920      	ldr	r0, [r4, #16]
    6c78:	f000 ea8a 	blx	7190 <__aeabi_memclr@@Base+0x1e8>
    6c7c:	f105 010c 	add.w	r1, r5, #12
    6c80:	4620      	mov	r0, r4
    6c82:	e8bd 4070 	ldmia.w	sp!, {r4, r5, r6, lr}
    6c86:	f000 b9d7 	b.w	7038 <__aeabi_memclr@@Base+0x90>
    6c8a:	d4d4      	bmi.n	6c36 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa4a>
    6c8c:	e92d 47f0 	stmdb	sp!, {r4, r5, r6, r7, r8, r9, sl, lr}
    6c90:	b082      	sub	sp, #8
    6c92:	4606      	mov	r6, r0
    6c94:	4830      	ldr	r0, [pc, #192]	@ (6d58 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb6c>)
    6c96:	460f      	mov	r7, r1
    6c98:	4669      	mov	r1, sp
    6c9a:	4698      	mov	r8, r3
    6c9c:	4691      	mov	r9, r2
    6c9e:	4478      	add	r0, pc
    6ca0:	6804      	ldr	r4, [r0, #0]
    6ca2:	6820      	ldr	r0, [r4, #0]
    6ca4:	9001      	str	r0, [sp, #4]
    6ca6:	2000      	movs	r0, #0
    6ca8:	9000      	str	r0, [sp, #0]
    6caa:	4630      	mov	r0, r6
    6cac:	f000 ec68 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    6cb0:	bb90      	cbnz	r0, 6d18 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb2c>
    6cb2:	9800      	ldr	r0, [sp, #0]
    6cb4:	2800      	cmp	r0, #0
    6cb6:	d411      	bmi.n	6cdc <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xaf0>
    6cb8:	2100      	movs	r1, #0
    6cba:	ebb1 7f10 	cmp.w	r1, r0, lsr #28
    6cbe:	d129      	bne.n	6d14 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb28>
    6cc0:	e9d7 1500 	ldrd	r1, r5, [r7]
    6cc4:	1a6b      	subs	r3, r5, r1
    6cc6:	111a      	asrs	r2, r3, #4
    6cc8:	ebb0 1f23 	cmp.w	r0, r3, asr #4
    6ccc:	d90a      	bls.n	6ce4 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xaf8>
    6cce:	1a81      	subs	r1, r0, r2
    6cd0:	4638      	mov	r0, r7
    6cd2:	f000 f843 	bl	6d5c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb70>
    6cd6:	f8d7 a004 	ldr.w	sl, [r7, #4]
    6cda:	e014      	b.n	6d06 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb1a>
    6cdc:	2008      	movs	r0, #8
    6cde:	f2c8 0000 	movt	r0, #32768	@ 0x8000
    6ce2:	e019      	b.n	6d18 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb2c>
    6ce4:	4290      	cmp	r0, r2
    6ce6:	d20d      	bcs.n	6d04 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb18>
    6ce8:	eb01 1a00 	add.w	sl, r1, r0, lsl #4
    6cec:	45aa      	cmp	sl, r5
    6cee:	d006      	beq.n	6cfe <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb12>
    6cf0:	f855 0d10 	ldr.w	r0, [r5, #-16]!
    6cf4:	6801      	ldr	r1, [r0, #0]
    6cf6:	4628      	mov	r0, r5
    6cf8:	4788      	blx	r1
    6cfa:	45aa      	cmp	sl, r5
    6cfc:	d1f8      	bne.n	6cf0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb04>
    6cfe:	f8c7 a004 	str.w	sl, [r7, #4]
    6d02:	e000      	b.n	6d06 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb1a>
    6d04:	46aa      	mov	sl, r5
    6d06:	683f      	ldr	r7, [r7, #0]
    6d08:	9900      	ldr	r1, [sp, #0]
    6d0a:	ebaa 0007 	sub.w	r0, sl, r7
    6d0e:	ebb1 1f20 	cmp.w	r1, r0, asr #4
    6d12:	d908      	bls.n	6d26 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb3a>
    6d14:	f06f 000b 	mvn.w	r0, #11
    6d18:	6821      	ldr	r1, [r4, #0]
    6d1a:	9a01      	ldr	r2, [sp, #4]
    6d1c:	1a89      	subs	r1, r1, r2
    6d1e:	d119      	bne.n	6d54 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb68>
    6d20:	b002      	add	sp, #8
    6d22:	e8bd 87f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, r9, sl, pc}
    6d26:	4557      	cmp	r7, sl
    6d28:	d012      	beq.n	6d50 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb64>
    6d2a:	eb06 0668 	add.w	r6, r6, r8, asr #1
    6d2e:	f008 0501 	and.w	r5, r8, #1
    6d32:	464a      	mov	r2, r9
    6d34:	b115      	cbz	r5, 6d3c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb50>
    6d36:	6830      	ldr	r0, [r6, #0]
    6d38:	f850 2009 	ldr.w	r2, [r0, r9]
    6d3c:	4630      	mov	r0, r6
    6d3e:	4639      	mov	r1, r7
    6d40:	4790      	blx	r2
    6d42:	2800      	cmp	r0, #0
    6d44:	d1e8      	bne.n	6d18 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb2c>
    6d46:	3710      	adds	r7, #16
    6d48:	2000      	movs	r0, #0
    6d4a:	45ba      	cmp	sl, r7
    6d4c:	d1f1      	bne.n	6d32 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb46>
    6d4e:	e7e3      	b.n	6d18 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb2c>
    6d50:	2000      	movs	r0, #0
    6d52:	e7e1      	b.n	6d18 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xb2c>
    6d54:	f000 e99c 	blx	7090 <__aeabi_memclr@@Base+0xe8>
    6d58:	1ed2      	subs	r2, r2, #3
    6d5a:	0000      	movs	r0, r0
    6d5c:	e92d 41f0 	stmdb	sp!, {r4, r5, r6, r7, r8, lr}
    6d60:	4604      	mov	r4, r0
    6d62:	460d      	mov	r5, r1
    6d64:	6840      	ldr	r0, [r0, #4]
    6d66:	68a1      	ldr	r1, [r4, #8]
    6d68:	1a0a      	subs	r2, r1, r0
    6d6a:	ebb5 1f22 	cmp.w	r5, r2, asr #4
    6d6e:	d91e      	bls.n	6dae <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbc2>
    6d70:	6822      	ldr	r2, [r4, #0]
    6d72:	eba0 0802 	sub.w	r8, r0, r2
    6d76:	eb05 1028 	add.w	r0, r5, r8, asr #4
    6d7a:	f1b0 5f80 	cmp.w	r0, #268435456	@ 0x10000000
    6d7e:	d262      	bcs.n	6e46 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc5a>
    6d80:	1a89      	subs	r1, r1, r2
    6d82:	f06f 4770 	mvn.w	r7, #4026531840	@ 0xf0000000
    6d86:	10ca      	asrs	r2, r1, #3
    6d88:	ebb0 0fe1 	cmp.w	r0, r1, asr #3
    6d8c:	bf88      	it	hi
    6d8e:	4602      	movhi	r2, r0
    6d90:	1108      	asrs	r0, r1, #4
    6d92:	f06f 4178 	mvn.w	r1, #4160749568	@ 0xf8000000
    6d96:	4288      	cmp	r0, r1
    6d98:	bf38      	it	cc
    6d9a:	4617      	movcc	r7, r2
    6d9c:	2600      	movs	r6, #0
    6d9e:	b1af      	cbz	r7, 6dcc <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbe0>
    6da0:	f1b7 5f80 	cmp.w	r7, #268435456	@ 0x10000000
    6da4:	d252      	bcs.n	6e4c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc60>
    6da6:	0138      	lsls	r0, r7, #4
    6da8:	f000 eb8a 	blx	74c0 <__aeabi_memclr@@Base+0x518>
    6dac:	e00f      	b.n	6dce <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbe2>
    6dae:	4a28      	ldr	r2, [pc, #160]	@ (6e50 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc64>)
    6db0:	2100      	movs	r1, #0
    6db2:	447a      	add	r2, pc
    6db4:	6812      	ldr	r2, [r2, #0]
    6db6:	3208      	adds	r2, #8
    6db8:	e9c0 2100 	strd	r2, r1, [r0]
    6dbc:	e9c0 1102 	strd	r1, r1, [r0, #8]
    6dc0:	6860      	ldr	r0, [r4, #4]
    6dc2:	3010      	adds	r0, #16
    6dc4:	3d01      	subs	r5, #1
    6dc6:	6060      	str	r0, [r4, #4]
    6dc8:	d1f6      	bne.n	6db8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbcc>
    6dca:	e03a      	b.n	6e42 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc56>
    6dcc:	2000      	movs	r0, #0
    6dce:	ea4f 1228 	mov.w	r2, r8, asr #4
    6dd2:	eb00 1107 	add.w	r1, r0, r7, lsl #4
    6dd6:	eb00 1002 	add.w	r0, r0, r2, lsl #4
    6dda:	4a1e      	ldr	r2, [pc, #120]	@ (6e54 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc68>)
    6ddc:	447a      	add	r2, pc
    6dde:	6812      	ldr	r2, [r2, #0]
    6de0:	f102 0308 	add.w	r3, r2, #8
    6de4:	4602      	mov	r2, r0
    6de6:	e9c2 3600 	strd	r3, r6, [r2]
    6dea:	e9c2 6602 	strd	r6, r6, [r2, #8]
    6dee:	3d01      	subs	r5, #1
    6df0:	f102 0210 	add.w	r2, r2, #16
    6df4:	d1f7      	bne.n	6de6 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xbfa>
    6df6:	e9d4 5700 	ldrd	r5, r7, [r4]
    6dfa:	42af      	cmp	r7, r5
    6dfc:	d00e      	beq.n	6e1c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc30>
    6dfe:	f840 3d10 	str.w	r3, [r0, #-16]!
    6e02:	ed57 0b03 	vldr	d16, [r7, #-12]
    6e06:	edc0 0b01 	vstr	d16, [r0, #4]
    6e0a:	f817 6c04 	ldrb.w	r6, [r7, #-4]
    6e0e:	3f10      	subs	r7, #16
    6e10:	42bd      	cmp	r5, r7
    6e12:	7306      	strb	r6, [r0, #12]
    6e14:	d1f3      	bne.n	6dfe <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc12>
    6e16:	e9d4 6500 	ldrd	r6, r5, [r4]
    6e1a:	e000      	b.n	6e1e <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc32>
    6e1c:	462e      	mov	r6, r5
    6e1e:	42b5      	cmp	r5, r6
    6e20:	e9c4 0200 	strd	r0, r2, [r4]
    6e24:	60a1      	str	r1, [r4, #8]
    6e26:	d006      	beq.n	6e36 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc4a>
    6e28:	f855 0d10 	ldr.w	r0, [r5, #-16]!
    6e2c:	6801      	ldr	r1, [r0, #0]
    6e2e:	4628      	mov	r0, r5
    6e30:	4788      	blx	r1
    6e32:	42ae      	cmp	r6, r5
    6e34:	d1f8      	bne.n	6e28 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc3c>
    6e36:	b126      	cbz	r6, 6e42 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xc56>
    6e38:	4630      	mov	r0, r6
    6e3a:	e8bd 41f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, lr}
    6e3e:	f000 b8ef 	b.w	7020 <__aeabi_memclr@@Base+0x78>
    6e42:	e8bd 81f0 	ldmia.w	sp!, {r4, r5, r6, r7, r8, pc}
    6e46:	4620      	mov	r0, r4
    6e48:	f000 ec72 	blx	7730 <__aeabi_memclr@@Base+0x788>
    6e4c:	f000 ec78 	blx	7740 <__aeabi_memclr@@Base+0x798>
    6e50:	1dee      	adds	r6, r5, #7
    6e52:	0000      	movs	r0, r0
    6e54:	1dc4      	adds	r4, r0, #7
    6e56:	0000      	movs	r0, r0
    6e58:	b510      	push	{r4, lr}
    6e5a:	480e      	ldr	r0, [pc, #56]	@ (6e94 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xca8>)
    6e5c:	490e      	ldr	r1, [pc, #56]	@ (6e98 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcac>)
    6e5e:	4c0f      	ldr	r4, [pc, #60]	@ (6e9c <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcb0>)
    6e60:	4478      	add	r0, pc
    6e62:	447c      	add	r4, pc
    6e64:	4479      	add	r1, pc
    6e66:	6800      	ldr	r0, [r0, #0]
    6e68:	4622      	mov	r2, r4
    6e6a:	f000 e9a2 	blx	71b0 <__aeabi_memclr@@Base+0x208>
    6e6e:	480c      	ldr	r0, [pc, #48]	@ (6ea0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcb4>)
    6e70:	490c      	ldr	r1, [pc, #48]	@ (6ea4 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcb8>)
    6e72:	4622      	mov	r2, r4
    6e74:	4478      	add	r0, pc
    6e76:	4479      	add	r1, pc
    6e78:	6800      	ldr	r0, [r0, #0]
    6e7a:	6809      	ldr	r1, [r1, #0]
    6e7c:	f000 e998 	blx	71b0 <__aeabi_memclr@@Base+0x208>
    6e80:	4809      	ldr	r0, [pc, #36]	@ (6ea8 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcbc>)
    6e82:	4622      	mov	r2, r4
    6e84:	4478      	add	r0, pc
    6e86:	6801      	ldr	r1, [r0, #0]
    6e88:	4808      	ldr	r0, [pc, #32]	@ (6eac <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcc0>)
    6e8a:	4478      	add	r0, pc
    6e8c:	e8bd 4010 	ldmia.w	sp!, {r4, lr}
    6e90:	f000 b896 	b.w	6fc0 <__aeabi_memclr@@Base+0x18>
    6e94:	1d44      	adds	r4, r0, #5
    6e96:	0000      	movs	r0, r0
    6e98:	2f28      	cmp	r7, #40	@ 0x28
    6e9a:	0000      	movs	r0, r0
    6e9c:	2f76      	cmp	r7, #118	@ 0x76
    6e9e:	0000      	movs	r0, r0
    6ea0:	1d34      	adds	r4, r6, #4
    6ea2:	0000      	movs	r0, r0
    6ea4:	1cfe      	adds	r6, r7, #3
    6ea6:	0000      	movs	r0, r0
    6ea8:	1d14      	adds	r4, r2, #4
    6eaa:	0000      	movs	r0, r0
    6eac:	f7f7 ffff 	bl	ffffeeae <__aeabi_memclr@@Base+0xffff7f06>
    6eb0:	b5f0      	push	{r4, r5, r6, r7, lr}
    6eb2:	b081      	sub	sp, #4
    6eb4:	4607      	mov	r7, r0
    6eb6:	4608      	mov	r0, r1
    6eb8:	460c      	mov	r4, r1
    6eba:	f000 eb52 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6ebe:	4605      	mov	r5, r0
    6ec0:	4620      	mov	r0, r4
    6ec2:	f000 eb56 	blx	7570 <__aeabi_memclr@@Base+0x5c8>
    6ec6:	2800      	cmp	r0, #0
    6ec8:	d407      	bmi.n	6eda <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcee>
    6eca:	4606      	mov	r6, r0
    6ecc:	1d39      	adds	r1, r7, #4
    6ece:	4620      	mov	r0, r4
    6ed0:	f000 eb56 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    6ed4:	b128      	cbz	r0, 6ee2 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcf6>
    6ed6:	b001      	add	sp, #4
    6ed8:	bdf0      	pop	{r4, r5, r6, r7, pc}
    6eda:	f06f 0015 	mvn.w	r0, #21
    6ede:	b001      	add	sp, #4
    6ee0:	bdf0      	pop	{r4, r5, r6, r7, pc}
    6ee2:	4620      	mov	r0, r4
    6ee4:	f000 eb3c 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6ee8:	1b40      	subs	r0, r0, r5
    6eea:	42b0      	cmp	r0, r6
    6eec:	d219      	bcs.n	6f22 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd36>
    6eee:	f107 0108 	add.w	r1, r7, #8
    6ef2:	4620      	mov	r0, r4
    6ef4:	f000 eb44 	blx	7580 <__aeabi_memclr@@Base+0x5d8>
    6ef8:	2800      	cmp	r0, #0
    6efa:	d1ec      	bne.n	6ed6 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcea>
    6efc:	4620      	mov	r0, r4
    6efe:	f000 eb30 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6f02:	1b40      	subs	r0, r0, r5
    6f04:	42b0      	cmp	r0, r6
    6f06:	d20c      	bcs.n	6f22 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd36>
    6f08:	f107 010c 	add.w	r1, r7, #12
    6f0c:	4620      	mov	r0, r4
    6f0e:	f000 eb40 	blx	7590 <__aeabi_memclr@@Base+0x5e8>
    6f12:	2800      	cmp	r0, #0
    6f14:	d1df      	bne.n	6ed6 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xcea>
    6f16:	4620      	mov	r0, r4
    6f18:	f000 eb22 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6f1c:	1b40      	subs	r0, r0, r5
    6f1e:	42b0      	cmp	r0, r6
    6f20:	d303      	bcc.n	6f2a <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd3e>
    6f22:	1971      	adds	r1, r6, r5
    6f24:	4620      	mov	r0, r4
    6f26:	f000 eb3c 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    6f2a:	2000      	movs	r0, #0
    6f2c:	b001      	add	sp, #4
    6f2e:	bdf0      	pop	{r4, r5, r6, r7, pc}
    6f30:	b570      	push	{r4, r5, r6, lr}
    6f32:	4606      	mov	r6, r0
    6f34:	4608      	mov	r0, r1
    6f36:	460c      	mov	r4, r1
    6f38:	f000 eb12 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6f3c:	4605      	mov	r5, r0
    6f3e:	4620      	mov	r0, r4
    6f40:	2100      	movs	r1, #0
    6f42:	f000 eb36 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6f46:	6871      	ldr	r1, [r6, #4]
    6f48:	4620      	mov	r0, r4
    6f4a:	f000 eb32 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6f4e:	b100      	cbz	r0, 6f52 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd66>
    6f50:	bd70      	pop	{r4, r5, r6, pc}
    6f52:	68b1      	ldr	r1, [r6, #8]
    6f54:	4620      	mov	r0, r4
    6f56:	f000 eb2c 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6f5a:	2800      	cmp	r0, #0
    6f5c:	d1f8      	bne.n	6f50 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd64>
    6f5e:	f996 100c 	ldrsb.w	r1, [r6, #12]
    6f62:	4620      	mov	r0, r4
    6f64:	f000 eb2c 	blx	75c0 <__aeabi_memclr@@Base+0x618>
    6f68:	2800      	cmp	r0, #0
    6f6a:	d1f1      	bne.n	6f50 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xd64>
    6f6c:	4620      	mov	r0, r4
    6f6e:	f000 eaf8 	blx	7560 <__aeabi_memclr@@Base+0x5b8>
    6f72:	4606      	mov	r6, r0
    6f74:	4620      	mov	r0, r4
    6f76:	4629      	mov	r1, r5
    6f78:	f000 eb12 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    6f7c:	1b71      	subs	r1, r6, r5
    6f7e:	4620      	mov	r0, r4
    6f80:	f000 eb16 	blx	75b0 <__aeabi_memclr@@Base+0x608>
    6f84:	4620      	mov	r0, r4
    6f86:	4631      	mov	r1, r6
    6f88:	f000 eb0a 	blx	75a0 <__aeabi_memclr@@Base+0x5f8>
    6f8c:	2000      	movs	r0, #0
    6f8e:	bd70      	pop	{r4, r5, r6, pc}

00006f90 <__aeabi_memcpy@@Base>:
    6f90:	01ee      	lsls	r6, r5, #7
    6f92:	Address 0x6f92 is out of bounds.


00006f94 <__aeabi_memmove@@Base>:
    6f94:	01f1      	lsls	r1, r6, #7
    6f96:	Address 0x6f96 is out of bounds.


00006f98 <__aeabi_memset@@Base>:
    6f98:	3001      	adds	r0, #1
    6f9a:	e1a0      	b.n	72de <__aeabi_memclr@@Base+0x336>
    6f9c:	1002      	asrs	r2, r0, #32
    6f9e:	e1a0      	b.n	72e2 <__aeabi_memclr@@Base+0x33a>
    6fa0:	2003      	movs	r0, #3
    6fa2:	e1a0      	b.n	72e6 <__aeabi_memclr@@Base+0x33e>
    6fa4:	01f1      	lsls	r1, r6, #7
    6fa6:	Address 0x6fa6 is out of bounds.


00006fa8 <__aeabi_memclr@@Base>:
    6fa8:	2001      	movs	r0, #1
    6faa:	e1a0      	b.n	72ee <__aeabi_memclr@@Base+0x346>
    6fac:	1000      	asrs	r0, r0, #32
    6fae:	e3b0      	b.n	7712 <__aeabi_memclr@@Base+0x76a>
    6fb0:	01ee      	lsls	r6, r5, #7
    6fb2:	ea00 f240 			@ <UNDEFINED> instruction: 0xea00f240
    6fb6:	1c20      	adds	r0, r4, #0
    6fb8:	f2c0 0c00 	movt	ip, #0
    6fbc:	44fc      	add	ip, pc
    6fbe:	4760      	bx	ip
    6fc0:	f240 1ce4 	movw	ip, #484	@ 0x1e4
    6fc4:	f2c0 0c00 	movt	ip, #0
    6fc8:	44fc      	add	ip, pc
    6fca:	4760      	bx	ip
    6fcc:	f240 1ce8 	movw	ip, #488	@ 0x1e8
    6fd0:	f2c0 0c00 	movt	ip, #0
    6fd4:	44fc      	add	ip, pc
    6fd6:	4760      	bx	ip
    6fd8:	f240 1cec 	movw	ip, #492	@ 0x1ec
    6fdc:	f2c0 0c00 	movt	ip, #0
    6fe0:	44fc      	add	ip, pc
    6fe2:	4760      	bx	ip
    6fe4:	f240 1cf0 	movw	ip, #496	@ 0x1f0
    6fe8:	f2c0 0c00 	movt	ip, #0
    6fec:	44fc      	add	ip, pc
    6fee:	4760      	bx	ip
    6ff0:	f240 2c04 	movw	ip, #516	@ 0x204
    6ff4:	f2c0 0c00 	movt	ip, #0
    6ff8:	44fc      	add	ip, pc
    6ffa:	4760      	bx	ip
    6ffc:	f240 2c08 	movw	ip, #520	@ 0x208
    7000:	f2c0 0c00 	movt	ip, #0
    7004:	44fc      	add	ip, pc
    7006:	4760      	bx	ip
    7008:	f240 2c0c 	movw	ip, #524	@ 0x20c
    700c:	f2c0 0c00 	movt	ip, #0
    7010:	44fc      	add	ip, pc
    7012:	4760      	bx	ip
    7014:	f240 3ca0 	movw	ip, #928	@ 0x3a0
    7018:	f2c0 0c00 	movt	ip, #0
    701c:	44fc      	add	ip, pc
    701e:	4760      	bx	ip
    7020:	f240 1c64 	movw	ip, #356	@ 0x164
    7024:	f2c0 0c00 	movt	ip, #0
    7028:	44fc      	add	ip, pc
    702a:	4760      	bx	ip
    702c:	f240 6cb8 	movw	ip, #1720	@ 0x6b8
    7030:	f2c0 0c00 	movt	ip, #0
    7034:	44fc      	add	ip, pc
    7036:	4760      	bx	ip
    7038:	f240 6cdc 	movw	ip, #1756	@ 0x6dc
    703c:	f2c0 0c00 	movt	ip, #0
    7040:	44fc      	add	ip, pc
    7042:	4760      	bx	ip

Disassembly of section .plt:

00007050 <.plt>:
    7050:	e004      	b.n	705c <__aeabi_memclr@@Base+0xb4>
    7052:	e52d      	b.n	6ab0 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0x8c4>
    7054:	e600      	b.n	6c58 <_ZNSt3__124__put_character_sequenceIcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_j@@Base+0xa6c>
    7056:	e28f      	b.n	7578 <__aeabi_memclr@@Base+0x5d0>
    7058:	ea01 e28e 			@ <UNDEFINED> instruction: 0xea01e28e
    705c:	fb5c e5be 			@ <UNDEFINED> instruction: 0xfb5ce5be
    7060:	d4d4      	bmi.n	700c <__aeabi_memclr@@Base+0x64>
    7062:	d4d4      	bmi.n	700e <__aeabi_memclr@@Base+0x66>
    7064:	d4d4      	bmi.n	7010 <__aeabi_memclr@@Base+0x68>
    7066:	d4d4      	bmi.n	7012 <__aeabi_memclr@@Base+0x6a>
    7068:	d4d4      	bmi.n	7014 <__aeabi_memclr@@Base+0x6c>
    706a:	d4d4      	bmi.n	7016 <__aeabi_memclr@@Base+0x6e>
    706c:	d4d4      	bmi.n	7018 <__aeabi_memclr@@Base+0x70>
    706e:	d4d4      	bmi.n	701a <__aeabi_memclr@@Base+0x72>
    7070:	c600      	stmia	r6!, {}
    7072:	e28f      	b.n	7594 <__aeabi_memclr@@Base+0x5ec>
    7074:	ca01      	ldmia	r2!, {r0}
    7076:	e28c      	b.n	7592 <__aeabi_memclr@@Base+0x5ea>
    7078:	fb44 e5bc 			@ <UNDEFINED> instruction: 0xfb44e5bc
    707c:	d4d4      	bmi.n	7028 <__aeabi_memclr@@Base+0x80>
    707e:	d4d4      	bmi.n	702a <__aeabi_memclr@@Base+0x82>
    7080:	c600      	stmia	r6!, {}
    7082:	e28f      	b.n	75a4 <__aeabi_memclr@@Base+0x5fc>
    7084:	ca01      	ldmia	r2!, {r0}
    7086:	e28c      	b.n	75a2 <__aeabi_memclr@@Base+0x5fa>
    7088:	fb38 e5bc 			@ <UNDEFINED> instruction: 0xfb38e5bc
    708c:	d4d4      	bmi.n	7038 <__aeabi_memclr@@Base+0x90>
    708e:	d4d4      	bmi.n	703a <__aeabi_memclr@@Base+0x92>
    7090:	c600      	stmia	r6!, {}
    7092:	e28f      	b.n	75b4 <__aeabi_memclr@@Base+0x60c>
    7094:	ca01      	ldmia	r2!, {r0}
    7096:	e28c      	b.n	75b2 <__aeabi_memclr@@Base+0x60a>
    7098:	fb2c e5bc 			@ <UNDEFINED> instruction: 0xfb2ce5bc
    709c:	d4d4      	bmi.n	7048 <__aeabi_memclr@@Base+0xa0>
    709e:	d4d4      	bmi.n	704a <__aeabi_memclr@@Base+0xa2>
    70a0:	c600      	stmia	r6!, {}
    70a2:	e28f      	b.n	75c4 <__aeabi_memclr@@Base+0x61c>
    70a4:	ca01      	ldmia	r2!, {r0}
    70a6:	e28c      	b.n	75c2 <__aeabi_memclr@@Base+0x61a>
    70a8:	fb20 e5bc 			@ <UNDEFINED> instruction: 0xfb20e5bc
    70ac:	d4d4      	bmi.n	7058 <__aeabi_memclr@@Base+0xb0>
    70ae:	d4d4      	bmi.n	705a <__aeabi_memclr@@Base+0xb2>
    70b0:	c600      	stmia	r6!, {}
    70b2:	e28f      	b.n	75d4 <__aeabi_memclr@@Base+0x62c>
    70b4:	ca01      	ldmia	r2!, {r0}
    70b6:	e28c      	b.n	75d2 <__aeabi_memclr@@Base+0x62a>
    70b8:	fb14 e5bc 			@ <UNDEFINED> instruction: 0xfb14e5bc
    70bc:	d4d4      	bmi.n	7068 <__aeabi_memclr@@Base+0xc0>
    70be:	d4d4      	bmi.n	706a <__aeabi_memclr@@Base+0xc2>
    70c0:	c600      	stmia	r6!, {}
    70c2:	e28f      	b.n	75e4 <__aeabi_memclr@@Base+0x63c>
    70c4:	ca01      	ldmia	r2!, {r0}
    70c6:	e28c      	b.n	75e2 <__aeabi_memclr@@Base+0x63a>
    70c8:	fb08 e5bc 			@ <UNDEFINED> instruction: 0xfb08e5bc
    70cc:	d4d4      	bmi.n	7078 <__aeabi_memclr@@Base+0xd0>
    70ce:	d4d4      	bmi.n	707a <__aeabi_memclr@@Base+0xd2>
    70d0:	c600      	stmia	r6!, {}
    70d2:	e28f      	b.n	75f4 <__aeabi_memclr@@Base+0x64c>
    70d4:	ca01      	ldmia	r2!, {r0}
    70d6:	e28c      	b.n	75f2 <__aeabi_memclr@@Base+0x64a>
    70d8:	fafc e5bc 			@ <UNDEFINED> instruction: 0xfafce5bc
    70dc:	d4d4      	bmi.n	7088 <__aeabi_memclr@@Base+0xe0>
    70de:	d4d4      	bmi.n	708a <__aeabi_memclr@@Base+0xe2>
    70e0:	c600      	stmia	r6!, {}
    70e2:	e28f      	b.n	7604 <__aeabi_memclr@@Base+0x65c>
    70e4:	ca01      	ldmia	r2!, {r0}
    70e6:	e28c      	b.n	7602 <__aeabi_memclr@@Base+0x65a>
    70e8:	faf0 e5bc 			@ <UNDEFINED> instruction: 0xfaf0e5bc
    70ec:	d4d4      	bmi.n	7098 <__aeabi_memclr@@Base+0xf0>
    70ee:	d4d4      	bmi.n	709a <__aeabi_memclr@@Base+0xf2>
    70f0:	c600      	stmia	r6!, {}
    70f2:	e28f      	b.n	7614 <__aeabi_memclr@@Base+0x66c>
    70f4:	ca01      	ldmia	r2!, {r0}
    70f6:	e28c      	b.n	7612 <__aeabi_memclr@@Base+0x66a>
    70f8:	fae4 e5bc 			@ <UNDEFINED> instruction: 0xfae4e5bc
    70fc:	d4d4      	bmi.n	70a8 <__aeabi_memclr@@Base+0x100>
    70fe:	d4d4      	bmi.n	70aa <__aeabi_memclr@@Base+0x102>
    7100:	c600      	stmia	r6!, {}
    7102:	e28f      	b.n	7624 <__aeabi_memclr@@Base+0x67c>
    7104:	ca01      	ldmia	r2!, {r0}
    7106:	e28c      	b.n	7622 <__aeabi_memclr@@Base+0x67a>
    7108:	fad8 e5bc 			@ <UNDEFINED> instruction: 0xfad8e5bc
    710c:	d4d4      	bmi.n	70b8 <__aeabi_memclr@@Base+0x110>
    710e:	d4d4      	bmi.n	70ba <__aeabi_memclr@@Base+0x112>
    7110:	c600      	stmia	r6!, {}
    7112:	e28f      	b.n	7634 <__aeabi_memclr@@Base+0x68c>
    7114:	ca01      	ldmia	r2!, {r0}
    7116:	e28c      	b.n	7632 <__aeabi_memclr@@Base+0x68a>
    7118:	facc e5bc 			@ <UNDEFINED> instruction: 0xfacce5bc
    711c:	d4d4      	bmi.n	70c8 <__aeabi_memclr@@Base+0x120>
    711e:	d4d4      	bmi.n	70ca <__aeabi_memclr@@Base+0x122>
    7120:	c600      	stmia	r6!, {}
    7122:	e28f      	b.n	7644 <__aeabi_memclr@@Base+0x69c>
    7124:	ca01      	ldmia	r2!, {r0}
    7126:	e28c      	b.n	7642 <__aeabi_memclr@@Base+0x69a>
    7128:	fac0 e5bc 			@ <UNDEFINED> instruction: 0xfac0e5bc
    712c:	d4d4      	bmi.n	70d8 <__aeabi_memclr@@Base+0x130>
    712e:	d4d4      	bmi.n	70da <__aeabi_memclr@@Base+0x132>
    7130:	c600      	stmia	r6!, {}
    7132:	e28f      	b.n	7654 <__aeabi_memclr@@Base+0x6ac>
    7134:	ca01      	ldmia	r2!, {r0}
    7136:	e28c      	b.n	7652 <__aeabi_memclr@@Base+0x6aa>
    7138:	fab4 e5bc 			@ <UNDEFINED> instruction: 0xfab4e5bc
    713c:	d4d4      	bmi.n	70e8 <__aeabi_memclr@@Base+0x140>
    713e:	d4d4      	bmi.n	70ea <__aeabi_memclr@@Base+0x142>
    7140:	c600      	stmia	r6!, {}
    7142:	e28f      	b.n	7664 <__aeabi_memclr@@Base+0x6bc>
    7144:	ca01      	ldmia	r2!, {r0}
    7146:	e28c      	b.n	7662 <__aeabi_memclr@@Base+0x6ba>
    7148:	faa8 e5bc 			@ <UNDEFINED> instruction: 0xfaa8e5bc
    714c:	d4d4      	bmi.n	70f8 <__aeabi_memclr@@Base+0x150>
    714e:	d4d4      	bmi.n	70fa <__aeabi_memclr@@Base+0x152>
    7150:	c600      	stmia	r6!, {}
    7152:	e28f      	b.n	7674 <__aeabi_memclr@@Base+0x6cc>
    7154:	ca01      	ldmia	r2!, {r0}
    7156:	e28c      	b.n	7672 <__aeabi_memclr@@Base+0x6ca>
    7158:	fa9c e5bc 			@ <UNDEFINED> instruction: 0xfa9ce5bc
    715c:	d4d4      	bmi.n	7108 <__aeabi_memclr@@Base+0x160>
    715e:	d4d4      	bmi.n	710a <__aeabi_memclr@@Base+0x162>
    7160:	c600      	stmia	r6!, {}
    7162:	e28f      	b.n	7684 <__aeabi_memclr@@Base+0x6dc>
    7164:	ca01      	ldmia	r2!, {r0}
    7166:	e28c      	b.n	7682 <__aeabi_memclr@@Base+0x6da>
    7168:	fa90 e5bc 			@ <UNDEFINED> instruction: 0xfa90e5bc
    716c:	d4d4      	bmi.n	7118 <__aeabi_memclr@@Base+0x170>
    716e:	d4d4      	bmi.n	711a <__aeabi_memclr@@Base+0x172>
    7170:	c600      	stmia	r6!, {}
    7172:	e28f      	b.n	7694 <__aeabi_memclr@@Base+0x6ec>
    7174:	ca01      	ldmia	r2!, {r0}
    7176:	e28c      	b.n	7692 <__aeabi_memclr@@Base+0x6ea>
    7178:	fa84 e5bc 			@ <UNDEFINED> instruction: 0xfa84e5bc
    717c:	d4d4      	bmi.n	7128 <__aeabi_memclr@@Base+0x180>
    717e:	d4d4      	bmi.n	712a <__aeabi_memclr@@Base+0x182>
    7180:	c600      	stmia	r6!, {}
    7182:	e28f      	b.n	76a4 <__aeabi_memclr@@Base+0x6fc>
    7184:	ca01      	ldmia	r2!, {r0}
    7186:	e28c      	b.n	76a2 <__aeabi_memclr@@Base+0x6fa>
    7188:	fa78 e5bc 			@ <UNDEFINED> instruction: 0xfa78e5bc
    718c:	d4d4      	bmi.n	7138 <__aeabi_memclr@@Base+0x190>
    718e:	d4d4      	bmi.n	713a <__aeabi_memclr@@Base+0x192>
    7190:	c600      	stmia	r6!, {}
    7192:	e28f      	b.n	76b4 <__aeabi_memclr@@Base+0x70c>
    7194:	ca01      	ldmia	r2!, {r0}
    7196:	e28c      	b.n	76b2 <__aeabi_memclr@@Base+0x70a>
    7198:	fa6c e5bc 			@ <UNDEFINED> instruction: 0xfa6ce5bc
    719c:	d4d4      	bmi.n	7148 <__aeabi_memclr@@Base+0x1a0>
    719e:	d4d4      	bmi.n	714a <__aeabi_memclr@@Base+0x1a2>
    71a0:	c600      	stmia	r6!, {}
    71a2:	e28f      	b.n	76c4 <__aeabi_memclr@@Base+0x71c>
    71a4:	ca01      	ldmia	r2!, {r0}
    71a6:	e28c      	b.n	76c2 <__aeabi_memclr@@Base+0x71a>
    71a8:	fa60 e5bc 			@ <UNDEFINED> instruction: 0xfa60e5bc
    71ac:	d4d4      	bmi.n	7158 <__aeabi_memclr@@Base+0x1b0>
    71ae:	d4d4      	bmi.n	715a <__aeabi_memclr@@Base+0x1b2>
    71b0:	c600      	stmia	r6!, {}
    71b2:	e28f      	b.n	76d4 <__aeabi_memclr@@Base+0x72c>
    71b4:	ca01      	ldmia	r2!, {r0}
    71b6:	e28c      	b.n	76d2 <__aeabi_memclr@@Base+0x72a>
    71b8:	fa54 e5bc 			@ <UNDEFINED> instruction: 0xfa54e5bc
    71bc:	d4d4      	bmi.n	7168 <__aeabi_memclr@@Base+0x1c0>
    71be:	d4d4      	bmi.n	716a <__aeabi_memclr@@Base+0x1c2>
    71c0:	c600      	stmia	r6!, {}
    71c2:	e28f      	b.n	76e4 <__aeabi_memclr@@Base+0x73c>
    71c4:	ca01      	ldmia	r2!, {r0}
    71c6:	e28c      	b.n	76e2 <__aeabi_memclr@@Base+0x73a>
    71c8:	fa48 e5bc 			@ <UNDEFINED> instruction: 0xfa48e5bc
    71cc:	d4d4      	bmi.n	7178 <__aeabi_memclr@@Base+0x1d0>
    71ce:	d4d4      	bmi.n	717a <__aeabi_memclr@@Base+0x1d2>
    71d0:	c600      	stmia	r6!, {}
    71d2:	e28f      	b.n	76f4 <__aeabi_memclr@@Base+0x74c>
    71d4:	ca01      	ldmia	r2!, {r0}
    71d6:	e28c      	b.n	76f2 <__aeabi_memclr@@Base+0x74a>
    71d8:	fa3c e5bc 			@ <UNDEFINED> instruction: 0xfa3ce5bc
    71dc:	d4d4      	bmi.n	7188 <__aeabi_memclr@@Base+0x1e0>
    71de:	d4d4      	bmi.n	718a <__aeabi_memclr@@Base+0x1e2>
    71e0:	c600      	stmia	r6!, {}
    71e2:	e28f      	b.n	7704 <__aeabi_memclr@@Base+0x75c>
    71e4:	ca01      	ldmia	r2!, {r0}
    71e6:	e28c      	b.n	7702 <__aeabi_memclr@@Base+0x75a>
    71e8:	fa30 e5bc 			@ <UNDEFINED> instruction: 0xfa30e5bc
    71ec:	d4d4      	bmi.n	7198 <__aeabi_memclr@@Base+0x1f0>
    71ee:	d4d4      	bmi.n	719a <__aeabi_memclr@@Base+0x1f2>
    71f0:	c600      	stmia	r6!, {}
    71f2:	e28f      	b.n	7714 <__aeabi_memclr@@Base+0x76c>
    71f4:	ca01      	ldmia	r2!, {r0}
    71f6:	e28c      	b.n	7712 <__aeabi_memclr@@Base+0x76a>
    71f8:	fa24 e5bc 			@ <UNDEFINED> instruction: 0xfa24e5bc
    71fc:	d4d4      	bmi.n	71a8 <__aeabi_memclr@@Base+0x200>
    71fe:	d4d4      	bmi.n	71aa <__aeabi_memclr@@Base+0x202>
    7200:	c600      	stmia	r6!, {}
    7202:	e28f      	b.n	7724 <__aeabi_memclr@@Base+0x77c>
    7204:	ca01      	ldmia	r2!, {r0}
    7206:	e28c      	b.n	7722 <__aeabi_memclr@@Base+0x77a>
    7208:	fa18 e5bc 			@ <UNDEFINED> instruction: 0xfa18e5bc
    720c:	d4d4      	bmi.n	71b8 <__aeabi_memclr@@Base+0x210>
    720e:	d4d4      	bmi.n	71ba <__aeabi_memclr@@Base+0x212>
    7210:	c600      	stmia	r6!, {}
    7212:	e28f      	b.n	7734 <__aeabi_memclr@@Base+0x78c>
    7214:	ca01      	ldmia	r2!, {r0}
    7216:	e28c      	b.n	7732 <__aeabi_memclr@@Base+0x78a>
    7218:	fa0c e5bc 			@ <UNDEFINED> instruction: 0xfa0ce5bc
    721c:	d4d4      	bmi.n	71c8 <__aeabi_memclr@@Base+0x220>
    721e:	d4d4      	bmi.n	71ca <__aeabi_memclr@@Base+0x222>
    7220:	c600      	stmia	r6!, {}
    7222:	e28f      	b.n	7744 <__aeabi_memclr@@Base+0x79c>
    7224:	ca01      	ldmia	r2!, {r0}
    7226:	e28c      	b.n	7742 <__aeabi_memclr@@Base+0x79a>
    7228:	fa00 e5bc 			@ <UNDEFINED> instruction: 0xfa00e5bc
    722c:	d4d4      	bmi.n	71d8 <__aeabi_memclr@@Base+0x230>
    722e:	d4d4      	bmi.n	71da <__aeabi_memclr@@Base+0x232>
    7230:	c600      	stmia	r6!, {}
    7232:	e28f      	b.n	7754 <__aeabi_memclr@@Base+0x7ac>
    7234:	ca01      	ldmia	r2!, {r0}
    7236:	e28c      	b.n	7752 <__aeabi_memclr@@Base+0x7aa>
    7238:	f9f4 e5bc 	ldr??.w	lr, [r4, #1468]	@ 0x5bc
    723c:	d4d4      	bmi.n	71e8 <__aeabi_memclr@@Base+0x240>
    723e:	d4d4      	bmi.n	71ea <__aeabi_memclr@@Base+0x242>
    7240:	c600      	stmia	r6!, {}
    7242:	e28f      	b.n	7764 <__aeabi_memclr@@Base+0x7bc>
    7244:	ca01      	ldmia	r2!, {r0}
    7246:	e28c      	b.n	7762 <__aeabi_memclr@@Base+0x7ba>
    7248:	f9e8 e5bc 	vld2.16	{d30[2],d32[2]}, [r8 :32], ip
    724c:	d4d4      	bmi.n	71f8 <__aeabi_memclr@@Base+0x250>
    724e:	d4d4      	bmi.n	71fa <__aeabi_memclr@@Base+0x252>
    7250:	c600      	stmia	r6!, {}
    7252:	e28f      	b.n	7774 <__aeabi_memclr@@Base+0x7cc>
    7254:	ca01      	ldmia	r2!, {r0}
    7256:	e28c      	b.n	7772 <__aeabi_memclr@@Base+0x7ca>
    7258:	f9dc e5bc 	ldr??.w	lr, [ip, #1468]	@ 0x5bc
    725c:	d4d4      	bmi.n	7208 <__aeabi_memclr@@Base+0x260>
    725e:	d4d4      	bmi.n	720a <__aeabi_memclr@@Base+0x262>
    7260:	c600      	stmia	r6!, {}
    7262:	e28f      	b.n	7784 <__aeabi_memclr@@Base+0x7dc>
    7264:	ca01      	ldmia	r2!, {r0}
    7266:	e28c      	b.n	7782 <__aeabi_memclr@@Base+0x7da>
    7268:	f9d0 e5bc 	ldr??.w	lr, [r0, #1468]	@ 0x5bc
    726c:	d4d4      	bmi.n	7218 <__aeabi_memclr@@Base+0x270>
    726e:	d4d4      	bmi.n	721a <__aeabi_memclr@@Base+0x272>
    7270:	c600      	stmia	r6!, {}
    7272:	e28f      	b.n	7794 <__aeabi_memclr@@Base+0x7ec>
    7274:	ca01      	ldmia	r2!, {r0}
    7276:	e28c      	b.n	7792 <__aeabi_memclr@@Base+0x7ea>
    7278:	f9c4 e5bc 	vst2.16	{d30[2],d32[2]}, [r4 :32], ip
    727c:	d4d4      	bmi.n	7228 <__aeabi_memclr@@Base+0x280>
    727e:	d4d4      	bmi.n	722a <__aeabi_memclr@@Base+0x282>
    7280:	c600      	stmia	r6!, {}
    7282:	e28f      	b.n	77a4 <__aeabi_memclr@@Base+0x7fc>
    7284:	ca01      	ldmia	r2!, {r0}
    7286:	e28c      	b.n	77a2 <__aeabi_memclr@@Base+0x7fa>
    7288:	f9b8 e5bc 	ldrsh.w	lr, [r8, #1468]	@ 0x5bc
    728c:	d4d4      	bmi.n	7238 <__aeabi_memclr@@Base+0x290>
    728e:	d4d4      	bmi.n	723a <__aeabi_memclr@@Base+0x292>
    7290:	c600      	stmia	r6!, {}
    7292:	e28f      	b.n	77b4 <__aeabi_memclr@@Base+0x80c>
    7294:	ca01      	ldmia	r2!, {r0}
    7296:	e28c      	b.n	77b2 <__aeabi_memclr@@Base+0x80a>
    7298:	f9ac e5bc 	vld2.16	{d14[2],d16[2]}, [ip :32], ip
    729c:	d4d4      	bmi.n	7248 <__aeabi_memclr@@Base+0x2a0>
    729e:	d4d4      	bmi.n	724a <__aeabi_memclr@@Base+0x2a2>
    72a0:	c600      	stmia	r6!, {}
    72a2:	e28f      	b.n	77c4 <__aeabi_memclr@@Base+0x81c>
    72a4:	ca01      	ldmia	r2!, {r0}
    72a6:	e28c      	b.n	77c2 <__aeabi_memclr@@Base+0x81a>
    72a8:	f9a0 e5bc 	vld2.16	{d14[2],d16[2]}, [r0 :32], ip
    72ac:	d4d4      	bmi.n	7258 <__aeabi_memclr@@Base+0x2b0>
    72ae:	d4d4      	bmi.n	725a <__aeabi_memclr@@Base+0x2b2>
    72b0:	c600      	stmia	r6!, {}
    72b2:	e28f      	b.n	77d4 <__aeabi_memclr@@Base+0x82c>
    72b4:	ca01      	ldmia	r2!, {r0}
    72b6:	e28c      	b.n	77d2 <__aeabi_memclr@@Base+0x82a>
    72b8:	f994 e5bc 	ldrsb.w	lr, [r4, #1468]	@ 0x5bc
    72bc:	d4d4      	bmi.n	7268 <__aeabi_memclr@@Base+0x2c0>
    72be:	d4d4      	bmi.n	726a <__aeabi_memclr@@Base+0x2c2>
    72c0:	c600      	stmia	r6!, {}
    72c2:	e28f      	b.n	77e4 <__aeabi_memclr@@Base+0x83c>
    72c4:	ca01      	ldmia	r2!, {r0}
    72c6:	e28c      	b.n	77e2 <__aeabi_memclr@@Base+0x83a>
    72c8:	f988 e5bc 	vst2.16	{d14[2],d16[2]}, [r8 :32], ip
    72cc:	d4d4      	bmi.n	7278 <__aeabi_memclr@@Base+0x2d0>
    72ce:	d4d4      	bmi.n	727a <__aeabi_memclr@@Base+0x2d2>
    72d0:	c600      	stmia	r6!, {}
    72d2:	e28f      	b.n	77f4 <__aeabi_memclr@@Base+0x84c>
    72d4:	ca01      	ldmia	r2!, {r0}
    72d6:	e28c      	b.n	77f2 <__aeabi_memclr@@Base+0x84a>
    72d8:	f97c e5bc 	ldr??.w	lr, [ip, <undefined>]
    72dc:	d4d4      	bmi.n	7288 <__aeabi_memclr@@Base+0x2e0>
    72de:	d4d4      	bmi.n	728a <__aeabi_memclr@@Base+0x2e2>
    72e0:	c600      	stmia	r6!, {}
    72e2:	e28f      	b.n	7804 <__aeabi_memclr@@Base+0x85c>
    72e4:	ca01      	ldmia	r2!, {r0}
    72e6:	e28c      	b.n	7802 <__aeabi_memclr@@Base+0x85a>
    72e8:	f970 e5bc 	ldr??.w	lr, [r0, <undefined>]
    72ec:	d4d4      	bmi.n	7298 <__aeabi_memclr@@Base+0x2f0>
    72ee:	d4d4      	bmi.n	729a <__aeabi_memclr@@Base+0x2f2>
    72f0:	c600      	stmia	r6!, {}
    72f2:	e28f      	b.n	7814 <__aeabi_memclr@@Base+0x86c>
    72f4:	ca01      	ldmia	r2!, {r0}
    72f6:	e28c      	b.n	7812 <__aeabi_memclr@@Base+0x86a>
    72f8:	f964 e5bc 	vld3.32	{d30,d32,d34}, [r4 :256], ip
    72fc:	d4d4      	bmi.n	72a8 <__aeabi_memclr@@Base+0x300>
    72fe:	d4d4      	bmi.n	72aa <__aeabi_memclr@@Base+0x302>
    7300:	c600      	stmia	r6!, {}
    7302:	e28f      	b.n	7824 <__aeabi_memclr@@Base+0x87c>
    7304:	ca01      	ldmia	r2!, {r0}
    7306:	e28c      	b.n	7822 <__aeabi_memclr@@Base+0x87a>
    7308:	f958 e5bc 	ldr??.w	lr, [r8, <undefined>]
    730c:	d4d4      	bmi.n	72b8 <__aeabi_memclr@@Base+0x310>
    730e:	d4d4      	bmi.n	72ba <__aeabi_memclr@@Base+0x312>
    7310:	c600      	stmia	r6!, {}
    7312:	e28f      	b.n	7834 <__aeabi_memclr@@Base+0x88c>
    7314:	ca01      	ldmia	r2!, {r0}
    7316:	e28c      	b.n	7832 <__aeabi_memclr@@Base+0x88a>
    7318:	f94c e5bc 	vst3.32	{d30,d32,d34}, [ip :256], ip
    731c:	d4d4      	bmi.n	72c8 <__aeabi_memclr@@Base+0x320>
    731e:	d4d4      	bmi.n	72ca <__aeabi_memclr@@Base+0x322>
    7320:	c600      	stmia	r6!, {}
    7322:	e28f      	b.n	7844 <__aeabi_memclr@@Base+0x89c>
    7324:	ca01      	ldmia	r2!, {r0}
    7326:	e28c      	b.n	7842 <__aeabi_memclr@@Base+0x89a>
    7328:	f940 e5bc 	vst3.32	{d30,d32,d34}, [r0 :256], ip
    732c:	d4d4      	bmi.n	72d8 <__aeabi_memclr@@Base+0x330>
    732e:	d4d4      	bmi.n	72da <__aeabi_memclr@@Base+0x332>
    7330:	c600      	stmia	r6!, {}
    7332:	e28f      	b.n	7854 <__aeabi_memclr@@Base+0x8ac>
    7334:	ca01      	ldmia	r2!, {r0}
    7336:	e28c      	b.n	7852 <__aeabi_memclr@@Base+0x8aa>
    7338:	f934 e5bc 	ldrsh.w	lr, [r4, <undefined>]
    733c:	d4d4      	bmi.n	72e8 <__aeabi_memclr@@Base+0x340>
    733e:	d4d4      	bmi.n	72ea <__aeabi_memclr@@Base+0x342>
    7340:	c600      	stmia	r6!, {}
    7342:	e28f      	b.n	7864 <__aeabi_memclr@@Base+0x8bc>
    7344:	ca01      	ldmia	r2!, {r0}
    7346:	e28c      	b.n	7862 <__aeabi_memclr@@Base+0x8ba>
    7348:	f928 e5bc 	vld3.32	{d14,d16,d18}, [r8 :256], ip
    734c:	d4d4      	bmi.n	72f8 <__aeabi_memclr@@Base+0x350>
    734e:	d4d4      	bmi.n	72fa <__aeabi_memclr@@Base+0x352>
    7350:	c600      	stmia	r6!, {}
    7352:	e28f      	b.n	7874 <__aeabi_memclr@@Base+0x8cc>
    7354:	ca01      	ldmia	r2!, {r0}
    7356:	e28c      	b.n	7872 <__aeabi_memclr@@Base+0x8ca>
    7358:	f91c e5bc 	ldrsb.w	lr, [ip, <undefined>]
    735c:	d4d4      	bmi.n	7308 <__aeabi_memclr@@Base+0x360>
    735e:	d4d4      	bmi.n	730a <__aeabi_memclr@@Base+0x362>
    7360:	c600      	stmia	r6!, {}
    7362:	e28f      	b.n	7884 <__aeabi_memclr@@Base+0x8dc>
    7364:	ca01      	ldmia	r2!, {r0}
    7366:	e28c      	b.n	7882 <__aeabi_memclr@@Base+0x8da>
    7368:	f910 e5bc 	ldrsb.w	lr, [r0, <undefined>]
    736c:	d4d4      	bmi.n	7318 <__aeabi_memclr@@Base+0x370>
    736e:	d4d4      	bmi.n	731a <__aeabi_memclr@@Base+0x372>
    7370:	c600      	stmia	r6!, {}
    7372:	e28f      	b.n	7894 <__aeabi_memclr@@Base+0x8ec>
    7374:	ca01      	ldmia	r2!, {r0}
    7376:	e28c      	b.n	7892 <__aeabi_memclr@@Base+0x8ea>
    7378:	f904 e5bc 	vst3.32	{d14,d16,d18}, [r4 :256], ip
    737c:	d4d4      	bmi.n	7328 <__aeabi_memclr@@Base+0x380>
    737e:	d4d4      	bmi.n	732a <__aeabi_memclr@@Base+0x382>
    7380:	c600      	stmia	r6!, {}
    7382:	e28f      	b.n	78a4 <__aeabi_memclr@@Base+0x8fc>
    7384:	ca01      	ldmia	r2!, {r0}
    7386:	e28c      	b.n	78a2 <__aeabi_memclr@@Base+0x8fa>
    7388:	f8f8 e5bc 	ldr??.w	lr, [r8, #1468]	@ 0x5bc
    738c:	d4d4      	bmi.n	7338 <__aeabi_memclr@@Base+0x390>
    738e:	d4d4      	bmi.n	733a <__aeabi_memclr@@Base+0x392>
    7390:	c600      	stmia	r6!, {}
    7392:	e28f      	b.n	78b4 <__aeabi_memclr@@Base+0x90c>
    7394:	ca01      	ldmia	r2!, {r0}
    7396:	e28c      	b.n	78b2 <__aeabi_memclr@@Base+0x90a>
    7398:	f8ec e5bc 	str??.w	lr, [ip, #1468]	@ 0x5bc
    739c:	d4d4      	bmi.n	7348 <__aeabi_memclr@@Base+0x3a0>
    739e:	d4d4      	bmi.n	734a <__aeabi_memclr@@Base+0x3a2>
    73a0:	c600      	stmia	r6!, {}
    73a2:	e28f      	b.n	78c4 <__aeabi_memclr@@Base+0x91c>
    73a4:	ca01      	ldmia	r2!, {r0}
    73a6:	e28c      	b.n	78c2 <__aeabi_memclr@@Base+0x91a>
    73a8:	f8e0 e5bc 	str??.w	lr, [r0, #1468]	@ 0x5bc
    73ac:	d4d4      	bmi.n	7358 <__aeabi_memclr@@Base+0x3b0>
    73ae:	d4d4      	bmi.n	735a <__aeabi_memclr@@Base+0x3b2>
    73b0:	c600      	stmia	r6!, {}
    73b2:	e28f      	b.n	78d4 <__aeabi_memclr@@Base+0x92c>
    73b4:	ca01      	ldmia	r2!, {r0}
    73b6:	e28c      	b.n	78d2 <__aeabi_memclr@@Base+0x92a>
    73b8:	f8d4 e5bc 	ldr.w	lr, [r4, #1468]	@ 0x5bc
    73bc:	d4d4      	bmi.n	7368 <__aeabi_memclr@@Base+0x3c0>
    73be:	d4d4      	bmi.n	736a <__aeabi_memclr@@Base+0x3c2>
    73c0:	c600      	stmia	r6!, {}
    73c2:	e28f      	b.n	78e4 <__aeabi_memclr@@Base+0x93c>
    73c4:	ca01      	ldmia	r2!, {r0}
    73c6:	e28c      	b.n	78e2 <__aeabi_memclr@@Base+0x93a>
    73c8:	f8c8 e5bc 	str.w	lr, [r8, #1468]	@ 0x5bc
    73cc:	d4d4      	bmi.n	7378 <__aeabi_memclr@@Base+0x3d0>
    73ce:	d4d4      	bmi.n	737a <__aeabi_memclr@@Base+0x3d2>
    73d0:	c600      	stmia	r6!, {}
    73d2:	e28f      	b.n	78f4 <__aeabi_memclr@@Base+0x94c>
    73d4:	ca01      	ldmia	r2!, {r0}
    73d6:	e28c      	b.n	78f2 <__aeabi_memclr@@Base+0x94a>
    73d8:	f8bc e5bc 	ldrh.w	lr, [ip, #1468]	@ 0x5bc
    73dc:	d4d4      	bmi.n	7388 <__aeabi_memclr@@Base+0x3e0>
    73de:	d4d4      	bmi.n	738a <__aeabi_memclr@@Base+0x3e2>
    73e0:	c600      	stmia	r6!, {}
    73e2:	e28f      	b.n	7904 <__aeabi_memclr@@Base+0x95c>
    73e4:	ca01      	ldmia	r2!, {r0}
    73e6:	e28c      	b.n	7902 <__aeabi_memclr@@Base+0x95a>
    73e8:	f8b0 e5bc 	ldrh.w	lr, [r0, #1468]	@ 0x5bc
    73ec:	d4d4      	bmi.n	7398 <__aeabi_memclr@@Base+0x3f0>
    73ee:	d4d4      	bmi.n	739a <__aeabi_memclr@@Base+0x3f2>
    73f0:	c600      	stmia	r6!, {}
    73f2:	e28f      	b.n	7914 <__aeabi_memclr@@Base+0x96c>
    73f4:	ca01      	ldmia	r2!, {r0}
    73f6:	e28c      	b.n	7912 <__aeabi_memclr@@Base+0x96a>
    73f8:	f8a4 e5bc 	strh.w	lr, [r4, #1468]	@ 0x5bc
    73fc:	d4d4      	bmi.n	73a8 <__aeabi_memclr@@Base+0x400>
    73fe:	d4d4      	bmi.n	73aa <__aeabi_memclr@@Base+0x402>
    7400:	c600      	stmia	r6!, {}
    7402:	e28f      	b.n	7924 <__aeabi_memclr@@Base+0x97c>
    7404:	ca01      	ldmia	r2!, {r0}
    7406:	e28c      	b.n	7922 <__aeabi_memclr@@Base+0x97a>
    7408:	f898 e5bc 	ldrb.w	lr, [r8, #1468]	@ 0x5bc
    740c:	d4d4      	bmi.n	73b8 <__aeabi_memclr@@Base+0x410>
    740e:	d4d4      	bmi.n	73ba <__aeabi_memclr@@Base+0x412>
    7410:	c600      	stmia	r6!, {}
    7412:	e28f      	b.n	7934 <__aeabi_memclr@@Base+0x98c>
    7414:	ca01      	ldmia	r2!, {r0}
    7416:	e28c      	b.n	7932 <__aeabi_memclr@@Base+0x98a>
    7418:	f88c e5bc 	strb.w	lr, [ip, #1468]	@ 0x5bc
    741c:	d4d4      	bmi.n	73c8 <__aeabi_memclr@@Base+0x420>
    741e:	d4d4      	bmi.n	73ca <__aeabi_memclr@@Base+0x422>
    7420:	c600      	stmia	r6!, {}
    7422:	e28f      	b.n	7944 <__aeabi_memclr@@Base+0x99c>
    7424:	ca01      	ldmia	r2!, {r0}
    7426:	e28c      	b.n	7942 <__aeabi_memclr@@Base+0x99a>
    7428:	f880 e5bc 	strb.w	lr, [r0, #1468]	@ 0x5bc
    742c:	d4d4      	bmi.n	73d8 <__aeabi_memclr@@Base+0x430>
    742e:	d4d4      	bmi.n	73da <__aeabi_memclr@@Base+0x432>
    7430:	c600      	stmia	r6!, {}
    7432:	e28f      	b.n	7954 <__aeabi_memclr@@Base+0x9ac>
    7434:	ca01      	ldmia	r2!, {r0}
    7436:	e28c      	b.n	7952 <__aeabi_memclr@@Base+0x9aa>
    7438:	f874 e5bc 	ldr??.w	lr, [r4, <undefined>]
    743c:	d4d4      	bmi.n	73e8 <__aeabi_memclr@@Base+0x440>
    743e:	d4d4      	bmi.n	73ea <__aeabi_memclr@@Base+0x442>
    7440:	c600      	stmia	r6!, {}
    7442:	e28f      	b.n	7964 <__aeabi_memclr@@Base+0x9bc>
    7444:	ca01      	ldmia	r2!, {r0}
    7446:	e28c      	b.n	7962 <__aeabi_memclr@@Base+0x9ba>
    7448:	f868 e5bc 	str??.w	lr, [r8, <undefined>]
    744c:	d4d4      	bmi.n	73f8 <__aeabi_memclr@@Base+0x450>
    744e:	d4d4      	bmi.n	73fa <__aeabi_memclr@@Base+0x452>
    7450:	c600      	stmia	r6!, {}
    7452:	e28f      	b.n	7974 <__aeabi_memclr@@Base+0x9cc>
    7454:	ca01      	ldmia	r2!, {r0}
    7456:	e28c      	b.n	7972 <__aeabi_memclr@@Base+0x9ca>
    7458:	f85c e5bc 	ldr.w	lr, [ip, <undefined>]
    745c:	d4d4      	bmi.n	7408 <__aeabi_memclr@@Base+0x460>
    745e:	d4d4      	bmi.n	740a <__aeabi_memclr@@Base+0x462>
    7460:	c600      	stmia	r6!, {}
    7462:	e28f      	b.n	7984 <__aeabi_memclr@@Base+0x9dc>
    7464:	ca01      	ldmia	r2!, {r0}
    7466:	e28c      	b.n	7982 <__aeabi_memclr@@Base+0x9da>
    7468:	f850 e5bc 	ldr.w	lr, [r0, <undefined>]
    746c:	d4d4      	bmi.n	7418 <__aeabi_memclr@@Base+0x470>
    746e:	d4d4      	bmi.n	741a <__aeabi_memclr@@Base+0x472>
    7470:	c600      	stmia	r6!, {}
    7472:	e28f      	b.n	7994 <__aeabi_memclr@@Base+0x9ec>
    7474:	ca01      	ldmia	r2!, {r0}
    7476:	e28c      	b.n	7992 <__aeabi_memclr@@Base+0x9ea>
    7478:	f844 e5bc 	str.w	lr, [r4, <undefined>]
    747c:	d4d4      	bmi.n	7428 <__aeabi_memclr@@Base+0x480>
    747e:	d4d4      	bmi.n	742a <__aeabi_memclr@@Base+0x482>
    7480:	c600      	stmia	r6!, {}
    7482:	e28f      	b.n	79a4 <__aeabi_memclr@@Base+0x9fc>
    7484:	ca01      	ldmia	r2!, {r0}
    7486:	e28c      	b.n	79a2 <__aeabi_memclr@@Base+0x9fa>
    7488:	f838 e5bc 	ldrh.w	lr, [r8, <undefined>]
    748c:	d4d4      	bmi.n	7438 <__aeabi_memclr@@Base+0x490>
    748e:	d4d4      	bmi.n	743a <__aeabi_memclr@@Base+0x492>
    7490:	c600      	stmia	r6!, {}
    7492:	e28f      	b.n	79b4 <__aeabi_memclr@@Base+0xa0c>
    7494:	ca01      	ldmia	r2!, {r0}
    7496:	e28c      	b.n	79b2 <__aeabi_memclr@@Base+0xa0a>
    7498:	f82c e5bc 	strh.w	lr, [ip, <undefined>]
    749c:	d4d4      	bmi.n	7448 <__aeabi_memclr@@Base+0x4a0>
    749e:	d4d4      	bmi.n	744a <__aeabi_memclr@@Base+0x4a2>
    74a0:	c600      	stmia	r6!, {}
    74a2:	e28f      	b.n	79c4 <__aeabi_memclr@@Base+0xa1c>
    74a4:	ca01      	ldmia	r2!, {r0}
    74a6:	e28c      	b.n	79c2 <__aeabi_memclr@@Base+0xa1a>
    74a8:	f820 e5bc 	strh.w	lr, [r0, <undefined>]
    74ac:	d4d4      	bmi.n	7458 <__aeabi_memclr@@Base+0x4b0>
    74ae:	d4d4      	bmi.n	745a <__aeabi_memclr@@Base+0x4b2>
    74b0:	c600      	stmia	r6!, {}
    74b2:	e28f      	b.n	79d4 <__aeabi_memclr@@Base+0xa2c>
    74b4:	ca01      	ldmia	r2!, {r0}
    74b6:	e28c      	b.n	79d2 <__aeabi_memclr@@Base+0xa2a>
    74b8:	f814 e5bc 	ldrb.w	lr, [r4, <undefined>]
    74bc:	d4d4      	bmi.n	7468 <__aeabi_memclr@@Base+0x4c0>
    74be:	d4d4      	bmi.n	746a <__aeabi_memclr@@Base+0x4c2>
    74c0:	c600      	stmia	r6!, {}
    74c2:	e28f      	b.n	79e4 <__aeabi_memclr@@Base+0xa3c>
    74c4:	ca01      	ldmia	r2!, {r0}
    74c6:	e28c      	b.n	79e2 <__aeabi_memclr@@Base+0xa3a>
    74c8:	f808 e5bc 	strb.w	lr, [r8, <undefined>]
    74cc:	d4d4      	bmi.n	7478 <__aeabi_memclr@@Base+0x4d0>
    74ce:	d4d4      	bmi.n	747a <__aeabi_memclr@@Base+0x4d2>
    74d0:	c600      	stmia	r6!, {}
    74d2:	e28f      	b.n	79f4 <__aeabi_memclr@@Base+0xa4c>
    74d4:	ca01      	ldmia	r2!, {r0}
    74d6:	e28c      	b.n	79f2 <__aeabi_memclr@@Base+0xa4a>
    74d8:	f7fc e5bc 	blx	ffc04054 <__aeabi_memclr@@Base+0xffbfd0ac>
    74dc:	d4d4      	bmi.n	7488 <__aeabi_memclr@@Base+0x4e0>
    74de:	d4d4      	bmi.n	748a <__aeabi_memclr@@Base+0x4e2>
    74e0:	c600      	stmia	r6!, {}
    74e2:	e28f      	b.n	7a04 <__aeabi_memclr@@Base+0xa5c>
    74e4:	ca01      	ldmia	r2!, {r0}
    74e6:	e28c      	b.n	7a02 <__aeabi_memclr@@Base+0xa5a>
    74e8:	f7f0 e5bc 	blx	ffbf8064 <__aeabi_memclr@@Base+0xffbf10bc>
    74ec:	d4d4      	bmi.n	7498 <__aeabi_memclr@@Base+0x4f0>
    74ee:	d4d4      	bmi.n	749a <__aeabi_memclr@@Base+0x4f2>
    74f0:	c600      	stmia	r6!, {}
    74f2:	e28f      	b.n	7a14 <__aeabi_memclr@@Base+0xa6c>
    74f4:	ca01      	ldmia	r2!, {r0}
    74f6:	e28c      	b.n	7a12 <__aeabi_memclr@@Base+0xa6a>
    74f8:	f7e4 e5bc 	blx	ffbec074 <__aeabi_memclr@@Base+0xffbe50cc>
    74fc:	d4d4      	bmi.n	74a8 <__aeabi_memclr@@Base+0x500>
    74fe:	d4d4      	bmi.n	74aa <__aeabi_memclr@@Base+0x502>
    7500:	c600      	stmia	r6!, {}
    7502:	e28f      	b.n	7a24 <__aeabi_memclr@@Base+0xa7c>
    7504:	ca01      	ldmia	r2!, {r0}
    7506:	e28c      	b.n	7a22 <__aeabi_memclr@@Base+0xa7a>
    7508:	f7d8 e5bc 	blx	ffbe0084 <__aeabi_memclr@@Base+0xffbd90dc>
    750c:	d4d4      	bmi.n	74b8 <__aeabi_memclr@@Base+0x510>
    750e:	d4d4      	bmi.n	74ba <__aeabi_memclr@@Base+0x512>
    7510:	c600      	stmia	r6!, {}
    7512:	e28f      	b.n	7a34 <__aeabi_memclr@@Base+0xa8c>
    7514:	ca01      	ldmia	r2!, {r0}
    7516:	e28c      	b.n	7a32 <__aeabi_memclr@@Base+0xa8a>
    7518:	f7cc e5bc 	blx	ffbd4094 <__aeabi_memclr@@Base+0xffbcd0ec>
    751c:	d4d4      	bmi.n	74c8 <__aeabi_memclr@@Base+0x520>
    751e:	d4d4      	bmi.n	74ca <__aeabi_memclr@@Base+0x522>
    7520:	c600      	stmia	r6!, {}
    7522:	e28f      	b.n	7a44 <__aeabi_memclr@@Base+0xa9c>
    7524:	ca01      	ldmia	r2!, {r0}
    7526:	e28c      	b.n	7a42 <__aeabi_memclr@@Base+0xa9a>
    7528:	f7c0 e5bc 	blx	ffbc80a4 <__aeabi_memclr@@Base+0xffbc10fc>
    752c:	d4d4      	bmi.n	74d8 <__aeabi_memclr@@Base+0x530>
    752e:	d4d4      	bmi.n	74da <__aeabi_memclr@@Base+0x532>
    7530:	c600      	stmia	r6!, {}
    7532:	e28f      	b.n	7a54 <__aeabi_memclr@@Base+0xaac>
    7534:	ca01      	ldmia	r2!, {r0}
    7536:	e28c      	b.n	7a52 <__aeabi_memclr@@Base+0xaaa>
    7538:	f7b4 e5bc 	blx	ffbbc0b4 <__aeabi_memclr@@Base+0xffbb510c>
    753c:	d4d4      	bmi.n	74e8 <__aeabi_memclr@@Base+0x540>
    753e:	d4d4      	bmi.n	74ea <__aeabi_memclr@@Base+0x542>
    7540:	c600      	stmia	r6!, {}
    7542:	e28f      	b.n	7a64 <__aeabi_memclr@@Base+0xabc>
    7544:	ca01      	ldmia	r2!, {r0}
    7546:	e28c      	b.n	7a62 <__aeabi_memclr@@Base+0xaba>
    7548:	f7a8 e5bc 	blx	ffbb00c4 <__aeabi_memclr@@Base+0xffba911c>
    754c:	d4d4      	bmi.n	74f8 <__aeabi_memclr@@Base+0x550>
    754e:	d4d4      	bmi.n	74fa <__aeabi_memclr@@Base+0x552>
    7550:	c600      	stmia	r6!, {}
    7552:	e28f      	b.n	7a74 <__aeabi_memclr@@Base+0xacc>
    7554:	ca01      	ldmia	r2!, {r0}
    7556:	e28c      	b.n	7a72 <__aeabi_memclr@@Base+0xaca>
    7558:	f79c e5bc 	blx	ffba40d4 <__aeabi_memclr@@Base+0xffb9d12c>
    755c:	d4d4      	bmi.n	7508 <__aeabi_memclr@@Base+0x560>
    755e:	d4d4      	bmi.n	750a <__aeabi_memclr@@Base+0x562>
    7560:	c600      	stmia	r6!, {}
    7562:	e28f      	b.n	7a84 <__aeabi_memclr@@Base+0xadc>
    7564:	ca01      	ldmia	r2!, {r0}
    7566:	e28c      	b.n	7a82 <__aeabi_memclr@@Base+0xada>
    7568:	f790 e5bc 	blx	ffb980e4 <__aeabi_memclr@@Base+0xffb9113c>
    756c:	d4d4      	bmi.n	7518 <__aeabi_memclr@@Base+0x570>
    756e:	d4d4      	bmi.n	751a <__aeabi_memclr@@Base+0x572>
    7570:	c600      	stmia	r6!, {}
    7572:	e28f      	b.n	7a94 <__aeabi_memclr@@Base+0xaec>
    7574:	ca01      	ldmia	r2!, {r0}
    7576:	e28c      	b.n	7a92 <__aeabi_memclr@@Base+0xaea>
    7578:	f784 e5bc 	blx	ffb8c0f4 <__aeabi_memclr@@Base+0xffb8514c>
    757c:	d4d4      	bmi.n	7528 <__aeabi_memclr@@Base+0x580>
    757e:	d4d4      	bmi.n	752a <__aeabi_memclr@@Base+0x582>
    7580:	c600      	stmia	r6!, {}
    7582:	e28f      	b.n	7aa4 <__aeabi_memclr@@Base+0xafc>
    7584:	ca01      	ldmia	r2!, {r0}
    7586:	e28c      	b.n	7aa2 <__aeabi_memclr@@Base+0xafa>
    7588:	f778 e5bc 	blx	ffb80104 <__aeabi_memclr@@Base+0xffb7915c>
    758c:	d4d4      	bmi.n	7538 <__aeabi_memclr@@Base+0x590>
    758e:	d4d4      	bmi.n	753a <__aeabi_memclr@@Base+0x592>
    7590:	c600      	stmia	r6!, {}
    7592:	e28f      	b.n	7ab4 <__aeabi_memclr@@Base+0xb0c>
    7594:	ca01      	ldmia	r2!, {r0}
    7596:	e28c      	b.n	7ab2 <__aeabi_memclr@@Base+0xb0a>
    7598:	f76c e5bc 	blx	ffb74114 <__aeabi_memclr@@Base+0xffb6d16c>
    759c:	d4d4      	bmi.n	7548 <__aeabi_memclr@@Base+0x5a0>
    759e:	d4d4      	bmi.n	754a <__aeabi_memclr@@Base+0x5a2>
    75a0:	c600      	stmia	r6!, {}
    75a2:	e28f      	b.n	7ac4 <__aeabi_memclr@@Base+0xb1c>
    75a4:	ca01      	ldmia	r2!, {r0}
    75a6:	e28c      	b.n	7ac2 <__aeabi_memclr@@Base+0xb1a>
    75a8:	f760 e5bc 	blx	ffb68124 <__aeabi_memclr@@Base+0xffb6117c>
    75ac:	d4d4      	bmi.n	7558 <__aeabi_memclr@@Base+0x5b0>
    75ae:	d4d4      	bmi.n	755a <__aeabi_memclr@@Base+0x5b2>
    75b0:	c600      	stmia	r6!, {}
    75b2:	e28f      	b.n	7ad4 <__aeabi_memclr@@Base+0xb2c>
    75b4:	ca01      	ldmia	r2!, {r0}
    75b6:	e28c      	b.n	7ad2 <__aeabi_memclr@@Base+0xb2a>
    75b8:	f754 e5bc 	blx	ffb5c134 <__aeabi_memclr@@Base+0xffb5518c>
    75bc:	d4d4      	bmi.n	7568 <__aeabi_memclr@@Base+0x5c0>
    75be:	d4d4      	bmi.n	756a <__aeabi_memclr@@Base+0x5c2>
    75c0:	c600      	stmia	r6!, {}
    75c2:	e28f      	b.n	7ae4 <__aeabi_memclr@@Base+0xb3c>
    75c4:	ca01      	ldmia	r2!, {r0}
    75c6:	e28c      	b.n	7ae2 <__aeabi_memclr@@Base+0xb3a>
    75c8:	f748 e5bc 	blx	ffb50144 <__aeabi_memclr@@Base+0xffb4919c>
    75cc:	d4d4      	bmi.n	7578 <__aeabi_memclr@@Base+0x5d0>
    75ce:	d4d4      	bmi.n	757a <__aeabi_memclr@@Base+0x5d2>
    75d0:	c600      	stmia	r6!, {}
    75d2:	e28f      	b.n	7af4 <__aeabi_memclr@@Base+0xb4c>
    75d4:	ca01      	ldmia	r2!, {r0}
    75d6:	e28c      	b.n	7af2 <__aeabi_memclr@@Base+0xb4a>
    75d8:	f73c e5bc 	blx	ffb44154 <__aeabi_memclr@@Base+0xffb3d1ac>
    75dc:	d4d4      	bmi.n	7588 <__aeabi_memclr@@Base+0x5e0>
    75de:	d4d4      	bmi.n	758a <__aeabi_memclr@@Base+0x5e2>
    75e0:	c600      	stmia	r6!, {}
    75e2:	e28f      	b.n	7b04 <__aeabi_memclr@@Base+0xb5c>
    75e4:	ca01      	ldmia	r2!, {r0}
    75e6:	e28c      	b.n	7b02 <__aeabi_memclr@@Base+0xb5a>
    75e8:	f730 e5bc 	blx	ffb38164 <__aeabi_memclr@@Base+0xffb311bc>
    75ec:	d4d4      	bmi.n	7598 <__aeabi_memclr@@Base+0x5f0>
    75ee:	d4d4      	bmi.n	759a <__aeabi_memclr@@Base+0x5f2>
    75f0:	c600      	stmia	r6!, {}
    75f2:	e28f      	b.n	7b14 <__aeabi_memclr@@Base+0xb6c>
    75f4:	ca01      	ldmia	r2!, {r0}
    75f6:	e28c      	b.n	7b12 <__aeabi_memclr@@Base+0xb6a>
    75f8:	f724 e5bc 	blx	ffb2c174 <__aeabi_memclr@@Base+0xffb251cc>
    75fc:	d4d4      	bmi.n	75a8 <__aeabi_memclr@@Base+0x600>
    75fe:	d4d4      	bmi.n	75aa <__aeabi_memclr@@Base+0x602>
    7600:	c600      	stmia	r6!, {}
    7602:	e28f      	b.n	7b24 <__aeabi_memclr@@Base+0xb7c>
    7604:	ca01      	ldmia	r2!, {r0}
    7606:	e28c      	b.n	7b22 <__aeabi_memclr@@Base+0xb7a>
    7608:	f718 e5bc 	blx	ffb20184 <__aeabi_memclr@@Base+0xffb191dc>
    760c:	d4d4      	bmi.n	75b8 <__aeabi_memclr@@Base+0x610>
    760e:	d4d4      	bmi.n	75ba <__aeabi_memclr@@Base+0x612>
    7610:	c600      	stmia	r6!, {}
    7612:	e28f      	b.n	7b34 <__aeabi_memclr@@Base+0xb8c>
    7614:	ca01      	ldmia	r2!, {r0}
    7616:	e28c      	b.n	7b32 <__aeabi_memclr@@Base+0xb8a>
    7618:	f70c e5bc 	blx	ffb14194 <__aeabi_memclr@@Base+0xffb0d1ec>
    761c:	d4d4      	bmi.n	75c8 <__aeabi_memclr@@Base+0x620>
    761e:	d4d4      	bmi.n	75ca <__aeabi_memclr@@Base+0x622>
    7620:	c600      	stmia	r6!, {}
    7622:	e28f      	b.n	7b44 <__aeabi_memclr@@Base+0xb9c>
    7624:	ca01      	ldmia	r2!, {r0}
    7626:	e28c      	b.n	7b42 <__aeabi_memclr@@Base+0xb9a>
    7628:	f700 e5bc 	blx	ffb081a4 <__aeabi_memclr@@Base+0xffb011fc>
    762c:	d4d4      	bmi.n	75d8 <__aeabi_memclr@@Base+0x630>
    762e:	d4d4      	bmi.n	75da <__aeabi_memclr@@Base+0x632>
    7630:	c600      	stmia	r6!, {}
    7632:	e28f      	b.n	7b54 <__aeabi_memclr@@Base+0xbac>
    7634:	ca01      	ldmia	r2!, {r0}
    7636:	e28c      	b.n	7b52 <__aeabi_memclr@@Base+0xbaa>
    7638:	f6f4 e5bc 	blx	ffafc1b4 <__aeabi_memclr@@Base+0xffaf520c>
    763c:	d4d4      	bmi.n	75e8 <__aeabi_memclr@@Base+0x640>
    763e:	d4d4      	bmi.n	75ea <__aeabi_memclr@@Base+0x642>
    7640:	c600      	stmia	r6!, {}
    7642:	e28f      	b.n	7b64 <__aeabi_memclr@@Base+0xbbc>
    7644:	ca01      	ldmia	r2!, {r0}
    7646:	e28c      	b.n	7b62 <__aeabi_memclr@@Base+0xbba>
    7648:	f6e8 e5bc 	blx	ffaf01c4 <__aeabi_memclr@@Base+0xffae921c>
    764c:	d4d4      	bmi.n	75f8 <__aeabi_memclr@@Base+0x650>
    764e:	d4d4      	bmi.n	75fa <__aeabi_memclr@@Base+0x652>
    7650:	c600      	stmia	r6!, {}
    7652:	e28f      	b.n	7b74 <__aeabi_memclr@@Base+0xbcc>
    7654:	ca01      	ldmia	r2!, {r0}
    7656:	e28c      	b.n	7b72 <__aeabi_memclr@@Base+0xbca>
    7658:	f6dc e5bc 	blx	ffae41d4 <__aeabi_memclr@@Base+0xffadd22c>
    765c:	d4d4      	bmi.n	7608 <__aeabi_memclr@@Base+0x660>
    765e:	d4d4      	bmi.n	760a <__aeabi_memclr@@Base+0x662>
    7660:	c600      	stmia	r6!, {}
    7662:	e28f      	b.n	7b84 <__aeabi_memclr@@Base+0xbdc>
    7664:	ca01      	ldmia	r2!, {r0}
    7666:	e28c      	b.n	7b82 <__aeabi_memclr@@Base+0xbda>
    7668:	f6d0 e5bc 	blx	ffad81e4 <__aeabi_memclr@@Base+0xffad123c>
    766c:	d4d4      	bmi.n	7618 <__aeabi_memclr@@Base+0x670>
    766e:	d4d4      	bmi.n	761a <__aeabi_memclr@@Base+0x672>
    7670:	c600      	stmia	r6!, {}
    7672:	e28f      	b.n	7b94 <__aeabi_memclr@@Base+0xbec>
    7674:	ca01      	ldmia	r2!, {r0}
    7676:	e28c      	b.n	7b92 <__aeabi_memclr@@Base+0xbea>
    7678:	f6c4 e5bc 	blx	ffacc1f4 <__aeabi_memclr@@Base+0xffac524c>
    767c:	d4d4      	bmi.n	7628 <__aeabi_memclr@@Base+0x680>
    767e:	d4d4      	bmi.n	762a <__aeabi_memclr@@Base+0x682>
    7680:	c600      	stmia	r6!, {}
    7682:	e28f      	b.n	7ba4 <__aeabi_memclr@@Base+0xbfc>
    7684:	ca01      	ldmia	r2!, {r0}
    7686:	e28c      	b.n	7ba2 <__aeabi_memclr@@Base+0xbfa>
    7688:	f6b8 e5bc 	blx	ffac0204 <__aeabi_memclr@@Base+0xffab925c>
    768c:	d4d4      	bmi.n	7638 <__aeabi_memclr@@Base+0x690>
    768e:	d4d4      	bmi.n	763a <__aeabi_memclr@@Base+0x692>
    7690:	c600      	stmia	r6!, {}
    7692:	e28f      	b.n	7bb4 <__aeabi_memclr@@Base+0xc0c>
    7694:	ca01      	ldmia	r2!, {r0}
    7696:	e28c      	b.n	7bb2 <__aeabi_memclr@@Base+0xc0a>
    7698:	f6ac e5bc 	blx	ffab4214 <__aeabi_memclr@@Base+0xffaad26c>
    769c:	d4d4      	bmi.n	7648 <__aeabi_memclr@@Base+0x6a0>
    769e:	d4d4      	bmi.n	764a <__aeabi_memclr@@Base+0x6a2>
    76a0:	c600      	stmia	r6!, {}
    76a2:	e28f      	b.n	7bc4 <__aeabi_memclr@@Base+0xc1c>
    76a4:	ca01      	ldmia	r2!, {r0}
    76a6:	e28c      	b.n	7bc2 <__aeabi_memclr@@Base+0xc1a>
    76a8:	f6a0 e5bc 	blx	ffaa8224 <__aeabi_memclr@@Base+0xffaa127c>
    76ac:	d4d4      	bmi.n	7658 <__aeabi_memclr@@Base+0x6b0>
    76ae:	d4d4      	bmi.n	765a <__aeabi_memclr@@Base+0x6b2>
    76b0:	c600      	stmia	r6!, {}
    76b2:	e28f      	b.n	7bd4 <__aeabi_memclr@@Base+0xc2c>
    76b4:	ca01      	ldmia	r2!, {r0}
    76b6:	e28c      	b.n	7bd2 <__aeabi_memclr@@Base+0xc2a>
    76b8:	f694 e5bc 	blx	ffa9c234 <__aeabi_memclr@@Base+0xffa9528c>
    76bc:	d4d4      	bmi.n	7668 <__aeabi_memclr@@Base+0x6c0>
    76be:	d4d4      	bmi.n	766a <__aeabi_memclr@@Base+0x6c2>
    76c0:	c600      	stmia	r6!, {}
    76c2:	e28f      	b.n	7be4 <__aeabi_memclr@@Base+0xc3c>
    76c4:	ca01      	ldmia	r2!, {r0}
    76c6:	e28c      	b.n	7be2 <__aeabi_memclr@@Base+0xc3a>
    76c8:	f688 e5bc 	blx	ffa90244 <__aeabi_memclr@@Base+0xffa8929c>
    76cc:	d4d4      	bmi.n	7678 <__aeabi_memclr@@Base+0x6d0>
    76ce:	d4d4      	bmi.n	767a <__aeabi_memclr@@Base+0x6d2>
    76d0:	c600      	stmia	r6!, {}
    76d2:	e28f      	b.n	7bf4 <__aeabi_memclr@@Base+0xc4c>
    76d4:	ca01      	ldmia	r2!, {r0}
    76d6:	e28c      	b.n	7bf2 <__aeabi_memclr@@Base+0xc4a>
    76d8:	f67c e5bc 	blx	ffa84254 <__aeabi_memclr@@Base+0xffa7d2ac>
    76dc:	d4d4      	bmi.n	7688 <__aeabi_memclr@@Base+0x6e0>
    76de:	d4d4      	bmi.n	768a <__aeabi_memclr@@Base+0x6e2>
    76e0:	c600      	stmia	r6!, {}
    76e2:	e28f      	b.n	7c04 <__aeabi_memclr@@Base+0xc5c>
    76e4:	ca01      	ldmia	r2!, {r0}
    76e6:	e28c      	b.n	7c02 <__aeabi_memclr@@Base+0xc5a>
    76e8:	f670 e5bc 	blx	ffa78264 <__aeabi_memclr@@Base+0xffa712bc>
    76ec:	d4d4      	bmi.n	7698 <__aeabi_memclr@@Base+0x6f0>
    76ee:	d4d4      	bmi.n	769a <__aeabi_memclr@@Base+0x6f2>
    76f0:	c600      	stmia	r6!, {}
    76f2:	e28f      	b.n	7c14 <__aeabi_memclr@@Base+0xc6c>
    76f4:	ca01      	ldmia	r2!, {r0}
    76f6:	e28c      	b.n	7c12 <__aeabi_memclr@@Base+0xc6a>
    76f8:	f664 e5bc 	blx	ffa6c274 <__aeabi_memclr@@Base+0xffa652cc>
    76fc:	d4d4      	bmi.n	76a8 <__aeabi_memclr@@Base+0x700>
    76fe:	d4d4      	bmi.n	76aa <__aeabi_memclr@@Base+0x702>
    7700:	c600      	stmia	r6!, {}
    7702:	e28f      	b.n	7c24 <__aeabi_memclr@@Base+0xc7c>
    7704:	ca01      	ldmia	r2!, {r0}
    7706:	e28c      	b.n	7c22 <__aeabi_memclr@@Base+0xc7a>
    7708:	f658 e5bc 	blx	ffa60284 <__aeabi_memclr@@Base+0xffa592dc>
    770c:	d4d4      	bmi.n	76b8 <__aeabi_memclr@@Base+0x710>
    770e:	d4d4      	bmi.n	76ba <__aeabi_memclr@@Base+0x712>
    7710:	c600      	stmia	r6!, {}
    7712:	e28f      	b.n	7c34 <__aeabi_memclr@@Base+0xc8c>
    7714:	ca01      	ldmia	r2!, {r0}
    7716:	e28c      	b.n	7c32 <__aeabi_memclr@@Base+0xc8a>
    7718:	f64c e5bc 	blx	ffa54294 <__aeabi_memclr@@Base+0xffa4d2ec>
    771c:	d4d4      	bmi.n	76c8 <__aeabi_memclr@@Base+0x720>
    771e:	d4d4      	bmi.n	76ca <__aeabi_memclr@@Base+0x722>
    7720:	c600      	stmia	r6!, {}
    7722:	e28f      	b.n	7c44 <__aeabi_memclr@@Base+0xc9c>
    7724:	ca01      	ldmia	r2!, {r0}
    7726:	e28c      	b.n	7c42 <__aeabi_memclr@@Base+0xc9a>
    7728:	f640 e5bc 	blx	ffa482a4 <__aeabi_memclr@@Base+0xffa412fc>
    772c:	d4d4      	bmi.n	76d8 <__aeabi_memclr@@Base+0x730>
    772e:	d4d4      	bmi.n	76da <__aeabi_memclr@@Base+0x732>
    7730:	c600      	stmia	r6!, {}
    7732:	e28f      	b.n	7c54 <__aeabi_memclr@@Base+0xcac>
    7734:	ca01      	ldmia	r2!, {r0}
    7736:	e28c      	b.n	7c52 <__aeabi_memclr@@Base+0xcaa>
    7738:	f634 e5bc 	blx	ffa3c2b4 <__aeabi_memclr@@Base+0xffa3530c>
    773c:	d4d4      	bmi.n	76e8 <__aeabi_memclr@@Base+0x740>
    773e:	d4d4      	bmi.n	76ea <__aeabi_memclr@@Base+0x742>
    7740:	c600      	stmia	r6!, {}
    7742:	e28f      	b.n	7c64 <__aeabi_memclr@@Base+0xcbc>
    7744:	ca01      	ldmia	r2!, {r0}
    7746:	e28c      	b.n	7c62 <__aeabi_memclr@@Base+0xcba>
    7748:	f628 e5bc 	blx	ffa302c4 <__aeabi_memclr@@Base+0xffa2931c>
    774c:	d4d4      	bmi.n	76f8 <__aeabi_memclr@@Base+0x750>
    774e:	d4d4      	bmi.n	76fa <__aeabi_memclr@@Base+0x752>
    7750:	c600      	stmia	r6!, {}
    7752:	e28f      	b.n	7c74 <__aeabi_memclr@@Base+0xccc>
    7754:	ca01      	ldmia	r2!, {r0}
    7756:	e28c      	b.n	7c72 <__aeabi_memclr@@Base+0xcca>
    7758:	f61c e5bc 	blx	ffa242d4 <__aeabi_memclr@@Base+0xffa1d32c>
    775c:	d4d4      	bmi.n	7708 <__aeabi_memclr@@Base+0x760>
    775e:	d4d4      	bmi.n	770a <__aeabi_memclr@@Base+0x762>
    7760:	c600      	stmia	r6!, {}
    7762:	e28f      	b.n	7c84 <__aeabi_memclr@@Base+0xcdc>
    7764:	ca01      	ldmia	r2!, {r0}
    7766:	e28c      	b.n	7c82 <__aeabi_memclr@@Base+0xcda>
    7768:	f610 e5bc 	blx	ffa182e4 <__aeabi_memclr@@Base+0xffa1133c>
    776c:	d4d4      	bmi.n	7718 <__aeabi_memclr@@Base+0x770>
    776e:	d4d4      	bmi.n	771a <__aeabi_memclr@@Base+0x772>
    7770:	c600      	stmia	r6!, {}
    7772:	e28f      	b.n	7c94 <__aeabi_memclr@@Base+0xcec>
    7774:	ca01      	ldmia	r2!, {r0}
    7776:	e28c      	b.n	7c92 <__aeabi_memclr@@Base+0xcea>
    7778:	f604 e5bc 	blx	ffa0c2f4 <__aeabi_memclr@@Base+0xffa0534c>
    777c:	d4d4      	bmi.n	7728 <__aeabi_memclr@@Base+0x780>
    777e:	d4d4      	bmi.n	772a <__aeabi_memclr@@Base+0x782>
